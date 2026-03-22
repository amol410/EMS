#!/bin/bash

echo "========================================="
echo "Testing v5.0 - Payroll Management"
echo "========================================="
echo ""

BASE_URL="http://localhost:8080"

# Check if backend is running
echo "[1] Health Check"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/actuator/health)
if [ "$RESPONSE" != "200" ] && [ "$RESPONSE" != "500" ]; then
    echo "✗ Backend not running (HTTP $RESPONSE)"
    exit 1
fi
echo "✓ Backend is running (HTTP $RESPONSE)"
echo ""

# Register and login as ADMIN
echo "[2] Register & Login as ADMIN"
curl -s -X POST $BASE_URL/api/auth/register \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}' > /dev/null

RESPONSE=$(curl -s -X POST $BASE_URL/api/auth/login \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}')

TOKEN=$(echo "$RESPONSE" | grep -o '"token":"[^"]*' | cut -d'"' -f4)
if [ -n "$TOKEN" ]; then
    echo "✓ Logged in successfully"
else
    echo "✗ Failed to login"
    exit 1
fi
echo ""

# Create an employee first for payroll testing
echo "[3] Creating test employee"
RESPONSE=$(curl -s -X POST $BASE_URL/api/employees \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "firstName": "Test",
        "lastName": "Employee",
        "email": "test.employee@test.com",
        "phone": "1234567890",
        "position": "Developer",
        "salary": 60000
    }')
EMPLOYEE_ID=$(echo "$RESPONSE" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
if [ -n "$EMPLOYEE_ID" ]; then
    echo "✓ Employee created (ID: $EMPLOYEE_ID)"
else
    echo "✗ Failed to create employee"
    EMPLOYEE_ID=1
fi
echo ""

# Test GET /api/payroll
echo "[4] GET /api/payroll"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/payroll \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY" | head -c 200
    echo "..."
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test POST /api/payroll/generate
echo "[5] POST /api/payroll/generate (Generate payroll for March 2026)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/payroll/generate \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"month\": 3,
        \"year\": 2026,
        \"employeeIds\": [$EMPLOYEE_ID]
    }")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY" | head -c 300
    echo "..."
    PAYROLL_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    PAYROLL_ID=1
fi
echo ""

# Test GET /api/payroll?month=3&year=2026
echo "[6] GET /api/payroll?month=3&year=2026"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" "$BASE_URL/api/payroll?month=3&year=2026" \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY" | head -c 300
    echo "..."
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test PUT /api/payroll/{id}/process
echo "[7] PUT /api/payroll/$PAYROLL_ID/process (Process payroll)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/payroll/$PAYROLL_ID/process \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test PUT /api/payroll/{id}/pay
echo "[8] PUT /api/payroll/$PAYROLL_ID/pay (Mark as paid)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/payroll/$PAYROLL_ID/pay \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test GET /api/payroll/my-payslips
echo "[9] GET /api/payroll/my-payslips"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/payroll/my-payslips \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY" | head -c 300
    echo "..."
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test GET /api/salary-revisions
echo "[10] GET /api/salary-revisions"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/salary-revisions \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY" | head -c 200
    echo "..."
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test POST /api/salary-revisions
echo "[11] POST /api/salary-revisions (Create salary revision)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/salary-revisions \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"employeeId\": $EMPLOYEE_ID,
        \"newSalary\": 75000,
        \"effectiveDate\": \"2026-04-01\",
        \"reason\": \"Performance increment\"
    }")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    REVISION_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    REVISION_ID=1
fi
echo ""

# Test GET /api/salary-revisions/{id}
echo "[12] GET /api/salary-revisions/$REVISION_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/salary-revisions/$REVISION_ID \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test GET /api/payroll/summary
echo "[13] GET /api/payroll/summary"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/payroll/summary \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test DELETE /api/salary-revisions/{id}
echo "[14] DELETE /api/salary-revisions/$REVISION_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X DELETE $BASE_URL/api/salary-revisions/$REVISION_ID \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
fi
echo ""

echo "========================================="
echo "v5.0 Testing Complete!"
echo "========================================="
