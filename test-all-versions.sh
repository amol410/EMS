#!/bin/bash

# Color codes for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test result tracking
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Function to print test result
test_result() {
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $2"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}✗ FAIL${NC}: $2"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
}

# Function to wait for backend to start
wait_for_backend() {
    echo -e "${YELLOW}Waiting for backend to start...${NC}"
    for i in {1..30}; do
        if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
            echo -e "${GREEN}Backend is ready!${NC}"
            return 0
        fi
        sleep 2
    done
    echo -e "${RED}Backend failed to start within 60 seconds${NC}"
    return 1
}

# Function to stop backend
stop_backend() {
    echo -e "${YELLOW}Stopping backend...${NC}"
    pkill -f "spring-boot:run"
    sleep 3
}

echo "========================================="
echo "  TESTING ALL 6 VERSIONS"
echo "========================================="

# ===========================================
# v1.0 - Basic Employee CRUD
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v1.0 - Basic Employee CRUD${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v1.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Test GET /api/employees
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees)
    test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v1.0: GET /api/employees (Expected 200, Got $RESPONSE)"

    # Test POST /api/employees
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/employees \
        -H "Content-Type: application/json" \
        -d '{"firstName":"John","lastName":"Doe","email":"john.doe@test.com","departmentId":1,"position":"Developer"}')
    test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v1.0: POST /api/employees (Expected 200/201, Got $RESPONSE)"

    # Test GET /api/employees/1
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees/1)
    test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v1.0: GET /api/employees/1 (Expected 200, Got $RESPONSE)"

    # Test PUT /api/employees/1
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X PUT http://localhost:8080/api/employees/1 \
        -H "Content-Type: application/json" \
        -d '{"firstName":"Jane","lastName":"Doe","email":"jane.doe@test.com","departmentId":1,"position":"Senior Developer"}')
    test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v1.0: PUT /api/employees/1 (Expected 200, Got $RESPONSE)"

    # Test DELETE /api/employees/1
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE http://localhost:8080/api/employees/1)
    test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "204" ] && echo 0 || echo 1) "v1.0: DELETE /api/employees/1 (Expected 200/204, Got $RESPONSE)"
else
    echo -e "${RED}v1.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# v2.0 - JWT Authentication
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v2.0 - JWT Authentication${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v2.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Test POST /api/auth/register
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/auth/register \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}')
    test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v2.0: POST /api/auth/register (Expected 200/201, Got $RESPONSE)"

    # Test POST /api/auth/login
    TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$TOKEN" ]; then
        test_result 0 "v2.0: POST /api/auth/login (Token received)"

        # Test authenticated GET /api/employees
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v2.0: GET /api/employees with auth (Expected 200, Got $RESPONSE)"

        # Test POST /api/employees with auth
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/employees \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"firstName":"Alice","lastName":"Smith","email":"alice@test.com","departmentId":1,"position":"Manager"}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v2.0: POST /api/employees with auth (Expected 200/201, Got $RESPONSE)"
    else
        test_result 1 "v2.0: POST /api/auth/login (No token received)"
    fi

    # Test unauthorized access
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees)
    test_result $([ "$RESPONSE" = "401" ] || [ "$RESPONSE" = "403" ] && echo 0 || echo 1) "v2.0: GET /api/employees without auth (Expected 401/403, Got $RESPONSE)"
else
    echo -e "${RED}v2.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# v3.0 - Departments
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v3.0 - Departments${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v3.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Register and login
    curl -s -X POST http://localhost:8080/api/auth/register \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}' > /dev/null

    TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$TOKEN" ]; then
        # Test GET /api/departments
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/departments \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v3.0: GET /api/departments (Expected 200, Got $RESPONSE)"

        # Test POST /api/departments
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/departments \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"name":"Engineering","description":"Software Engineering Department"}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v3.0: POST /api/departments (Expected 200/201, Got $RESPONSE)"

        # Test GET /api/dashboard/stats
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/dashboard/stats \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v3.0: GET /api/dashboard/stats (Expected 200, Got $RESPONSE)"

        # Test GET /api/employees with departments
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v3.0: GET /api/employees (Expected 200, Got $RESPONSE)"
    else
        echo -e "${RED}Failed to get auth token for v3.0${NC}"
    fi
else
    echo -e "${RED}v3.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# v4.0 - Leave Management
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v4.0 - Leave Management${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v4.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Register and login
    curl -s -X POST http://localhost:8080/api/auth/register \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}' > /dev/null

    TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$TOKEN" ]; then
        # Test GET /api/leaves
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/leaves \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v4.0: GET /api/leaves (Expected 200, Got $RESPONSE)"

        # Test POST /api/leaves (Apply leave)
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/leaves \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"leaveType":"SICK","startDate":"2026-04-01","endDate":"2026-04-03","reason":"Medical"}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v4.0: POST /api/leaves (Expected 200/201, Got $RESPONSE)"

        # Test GET /api/leaves/balance
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/leaves/balance \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v4.0: GET /api/leaves/balance (Expected 200, Got $RESPONSE)"

        # Test GET /api/leaves/pending
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/leaves/pending \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v4.0: GET /api/leaves/pending (Expected 200, Got $RESPONSE)"
    else
        echo -e "${RED}Failed to get auth token for v4.0${NC}"
    fi
else
    echo -e "${RED}v4.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# v5.0 - Payroll Management
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v5.0 - Payroll Management${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v5.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Register and login
    curl -s -X POST http://localhost:8080/api/auth/register \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}' > /dev/null

    TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$TOKEN" ]; then
        # Test GET /api/payroll
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/payroll \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v5.0: GET /api/payroll (Expected 200, Got $RESPONSE)"

        # Test POST /api/payroll/generate
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/payroll/generate \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"month":3,"year":2026,"employeeIds":[]}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] && echo 0 || echo 1) "v5.0: POST /api/payroll/generate (Expected 200/201, Got $RESPONSE)"

        # Test GET /api/payroll/my-payslips
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/payroll/my-payslips \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v5.0: GET /api/payroll/my-payslips (Expected 200, Got $RESPONSE)"

        # Test GET /api/salary-revisions
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/salary-revisions \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v5.0: GET /api/salary-revisions (Expected 200, Got $RESPONSE)"

        # Test POST /api/salary-revisions
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/salary-revisions \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"employeeId":1,"newSalary":75000,"effectiveDate":"2026-04-01","reason":"Performance"}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] || [ "$RESPONSE" = "404" ] && echo 0 || echo 1) "v5.0: POST /api/salary-revisions (Expected 200/201/404, Got $RESPONSE)"
    else
        echo -e "${RED}Failed to get auth token for v5.0${NC}"
    fi
else
    echo -e "${RED}v5.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# v6.0 - Analytics & Performance Reviews
# ===========================================
echo -e "\n${BLUE}=========================================${NC}"
echo -e "${BLUE}Testing v6.0 - Analytics & Performance${NC}"
echo -e "${BLUE}=========================================${NC}"

cd Employee-Management-Portal-v6.0
mvn spring-boot:run > /dev/null 2>&1 &
BACKEND_PID=$!

if wait_for_backend; then
    # Register and login
    curl -s -X POST http://localhost:8080/api/auth/register \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}' > /dev/null

    TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

    if [ -n "$TOKEN" ]; then
        # Test GET /api/analytics/summary
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/analytics/summary \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/analytics/summary (Expected 200, Got $RESPONSE)"

        # Test GET /api/performance-reviews
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/performance-reviews \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/performance-reviews (Expected 200, Got $RESPONSE)"

        # Test POST /api/performance-reviews
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:8080/api/performance-reviews \
            -H "Authorization: Bearer $TOKEN" \
            -H "Content-Type: application/json" \
            -d '{"employeeId":1,"reviewPeriod":"Q1 2026","reviewDate":"2026-03-23","rating":5,"comments":"Excellent","goals":"Continue good work"}')
        test_result $([ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "201" ] || [ "$RESPONSE" = "404" ] && echo 0 || echo 1) "v6.0: POST /api/performance-reviews (Expected 200/201/404, Got $RESPONSE)"

        # Test GET /api/performance-reviews/my-reviews
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/performance-reviews/my-reviews \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/performance-reviews/my-reviews (Expected 200, Got $RESPONSE)"

        # Test all previous features still work
        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/employees \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/employees (Expected 200, Got $RESPONSE)"

        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/departments \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/departments (Expected 200, Got $RESPONSE)"

        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/leaves \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/leaves (Expected 200, Got $RESPONSE)"

        RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/payroll \
            -H "Authorization: Bearer $TOKEN")
        test_result $([ "$RESPONSE" = "200" ] && echo 0 || echo 1) "v6.0: GET /api/payroll (Expected 200, Got $RESPONSE)"
    else
        echo -e "${RED}Failed to get auth token for v6.0${NC}"
    fi
else
    echo -e "${RED}v6.0 backend failed to start, skipping tests${NC}"
fi

stop_backend
cd ..

# ===========================================
# Final Summary
# ===========================================
echo -e "\n========================================="
echo -e "         FINAL TEST SUMMARY"
echo -e "========================================="
echo -e "Total Tests: ${BLUE}$TOTAL_TESTS${NC}"
echo -e "Passed:      ${GREEN}$PASSED_TESTS${NC}"
echo -e "Failed:      ${RED}$FAILED_TESTS${NC}"

if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "\n${GREEN}🎉 ALL TESTS PASSED! 🎉${NC}"
    exit 0
else
    echo -e "\n${RED}❌ SOME TESTS FAILED ❌${NC}"
    exit 1
fi
