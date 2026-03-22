#!/bin/bash

echo "========================================="
echo "Testing v1.0 - Basic Employee CRUD"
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

# Test GET /api/employees
echo "[2] GET /api/employees"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/employees)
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

# Test POST /api/employees
echo "[3] POST /api/employees (Create new employee)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/employees \
    -H "Content-Type: application/json" \
    -d '{
        "firstName": "John",
        "lastName": "Doe",
        "email": "john.doe@test.com",
        "phone": "1234567890",
        "position": "Software Developer",
        "department": "Engineering"
    }')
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

# Test GET /api/employees/{id}
echo "[4] GET /api/employees/$EMPLOYEE_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/employees/$EMPLOYEE_ID)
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

# Test PUT /api/employees/{id}
echo "[5] PUT /api/employees/$EMPLOYEE_ID (Update employee)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/employees/$EMPLOYEE_ID \
    -H "Content-Type: application/json" \
    -d '{
        "firstName": "Jane",
        "lastName": "Doe",
        "email": "jane.doe@test.com",
        "phone": "0987654321",
        "position": "Senior Software Developer",
        "department": "Engineering"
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

# Test GET /api/employees (with search)
echo "[6] GET /api/employees?search=Jane"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" "$BASE_URL/api/employees?search=Jane")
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

# Test DELETE /api/employees/{id}
echo "[7] DELETE /api/employees/$EMPLOYEE_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X DELETE $BASE_URL/api/employees/$EMPLOYEE_ID)
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
fi
echo ""

echo "========================================="
echo "v1.0 Testing Complete!"
echo "========================================="
