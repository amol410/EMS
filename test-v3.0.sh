#!/bin/bash

echo "========================================="
echo "Testing v3.0 - Departments"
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

# Test GET /api/departments
echo "[3] GET /api/departments"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/departments \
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

# Test POST /api/departments
echo "[4] POST /api/departments (Create Engineering dept)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/departments \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "Engineering",
        "description": "Software Engineering Department"
    }')
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    DEPT_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    DEPT_ID=1
fi
echo ""

# Test POST /api/departments (Create HR dept)
echo "[5] POST /api/departments (Create HR dept)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/departments \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "Human Resources",
        "description": "HR Department"
    }')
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

# Test GET /api/departments/{id}
echo "[6] GET /api/departments/$DEPT_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/departments/$DEPT_ID \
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

# Test PUT /api/departments/{id}
echo "[7] PUT /api/departments/$DEPT_ID (Update department)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/departments/$DEPT_ID \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "Engineering & Technology",
        "description": "Engineering and Technology Department"
    }')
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

# Test GET /api/dashboard/stats
echo "[8] GET /api/dashboard/stats"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/dashboard/stats \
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

# Test POST /api/employees with department
echo "[9] POST /api/employees (With department assignment)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/employees \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"firstName\": \"Bob\",
        \"lastName\": \"Developer\",
        \"email\": \"bob@test.com\",
        \"phone\": \"1234567890\",
        \"position\": \"Software Developer\",
        \"departmentId\": $DEPT_ID
    }")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    EMPLOYEE_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    EMPLOYEE_ID=1
fi
echo ""

# Test GET /api/employees (should show department info)
echo "[10] GET /api/employees (With department info)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/employees \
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

# Test DELETE /api/departments/{id}
echo "[11] DELETE /api/departments/$DEPT_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X DELETE $BASE_URL/api/departments/$DEPT_ID \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ] || [ "$HTTP_CODE" = "409" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    if [ "$HTTP_CODE" = "409" ]; then
        echo "  (Conflict - department has employees, which is expected)"
    fi
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
fi
echo ""

echo "========================================="
echo "v3.0 Testing Complete!"
echo "========================================="
