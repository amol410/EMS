#!/bin/bash

echo "========================================="
echo "Testing v6.0 - Analytics & Performance"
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

# Create test employee for reviews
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

# Test GET /api/analytics/summary
echo "[4] GET /api/analytics/summary"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/analytics/summary \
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

# Test GET /api/performance-reviews
echo "[5] GET /api/performance-reviews"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/performance-reviews \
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

# Test POST /api/performance-reviews (5-star review)
echo "[6] POST /api/performance-reviews (Create 5-star review)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/performance-reviews \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"employeeId\": $EMPLOYEE_ID,
        \"reviewPeriod\": \"Q1 2026\",
        \"reviewDate\": \"2026-03-23\",
        \"rating\": 5,
        \"comments\": \"Excellent performance! Exceeded all expectations.\",
        \"goals\": \"Continue excellent work and mentor junior developers\"
    }")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    REVIEW_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    REVIEW_ID=1
fi
echo ""

# Test POST /api/performance-reviews (4-star review)
echo "[7] POST /api/performance-reviews (Create 4-star review)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/performance-reviews \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"employeeId\": $EMPLOYEE_ID,
        \"reviewPeriod\": \"Q4 2025\",
        \"reviewDate\": \"2025-12-31\",
        \"rating\": 4,
        \"comments\": \"Good performance with room for improvement.\",
        \"goals\": \"Improve code review quality\"
    }")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
fi
echo ""

# Test GET /api/performance-reviews/{id}
echo "[8] GET /api/performance-reviews/$REVIEW_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/performance-reviews/$REVIEW_ID \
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

# Test GET /api/performance-reviews/my-reviews
echo "[9] GET /api/performance-reviews/my-reviews"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/performance-reviews/my-reviews \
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

# Test GET /api/performance-reviews?period=Q1 2026
echo "[10] GET /api/performance-reviews?period=Q1 2026"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" "$BASE_URL/api/performance-reviews?period=Q1%202026" \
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

# Test GET /api/performance-reviews?rating=5
echo "[11] GET /api/performance-reviews?rating=5"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" "$BASE_URL/api/performance-reviews?rating=5" \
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

# Test PUT /api/performance-reviews/{id}
echo "[12] PUT /api/performance-reviews/$REVIEW_ID (Update review)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/performance-reviews/$REVIEW_ID \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"employeeId\": $EMPLOYEE_ID,
        \"reviewPeriod\": \"Q1 2026\",
        \"reviewDate\": \"2026-03-23\",
        \"rating\": 5,
        \"comments\": \"Outstanding performance! Consistently exceeds expectations.\",
        \"goals\": \"Lead major projects and mentor team members\"
    }")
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

# Test backwards compatibility - all previous features
echo "[13] Testing backwards compatibility..."
echo ""

echo "  [13a] GET /api/employees"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/employees \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi

echo "  [13b] GET /api/departments"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/departments \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi

echo "  [13c] GET /api/dashboard/stats"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/dashboard/stats \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi

echo "  [13d] GET /api/leaves"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/leaves \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi

echo "  [13e] GET /api/payroll"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/payroll \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi

echo "  [13f] GET /api/salary-revisions"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/salary-revisions \
    -H "Authorization: Bearer $TOKEN")
if [ "$RESPONSE" = "200" ]; then
    echo "  ✓ PASS (HTTP $RESPONSE)"
else
    echo "  ✗ FAIL (HTTP $RESPONSE)"
fi
echo ""

# Test DELETE /api/performance-reviews/{id}
echo "[14] DELETE /api/performance-reviews/$REVIEW_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X DELETE $BASE_URL/api/performance-reviews/$REVIEW_ID \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
fi
echo ""

# Re-check analytics after creating reviews
echo "[15] GET /api/analytics/summary (After creating reviews)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/analytics/summary \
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

echo "========================================="
echo "v6.0 Testing Complete!"
echo "========================================="
