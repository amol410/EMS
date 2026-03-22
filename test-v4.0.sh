#!/bin/bash

echo "========================================="
echo "Testing v4.0 - Leave Management"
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

# Test GET /api/leaves
echo "[3] GET /api/leaves"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/leaves \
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

# Test POST /api/leaves (Apply for leave)
echo "[4] POST /api/leaves (Apply for SICK leave)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/leaves \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "leaveType": "SICK",
        "startDate": "2026-04-01",
        "endDate": "2026-04-03",
        "reason": "Medical checkup"
    }')
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    LEAVE_ID=$(echo "$BODY" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
    echo "Response: $BODY"
    LEAVE_ID=1
fi
echo ""

# Test POST /api/leaves (Apply for VACATION leave)
echo "[5] POST /api/leaves (Apply for VACATION leave)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X POST $BASE_URL/api/leaves \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "leaveType": "VACATION",
        "startDate": "2026-05-15",
        "endDate": "2026-05-20",
        "reason": "Family vacation"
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

# Test GET /api/leaves/pending
echo "[6] GET /api/leaves/pending"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/leaves/pending \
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

# Test PUT /api/leaves/{id}/approve
echo "[7] PUT /api/leaves/$LEAVE_ID/approve"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/leaves/$LEAVE_ID/approve \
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

# Create another leave for rejection test
RESPONSE=$(curl -s -X POST $BASE_URL/api/leaves \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "leaveType": "PERSONAL",
        "startDate": "2026-06-01",
        "endDate": "2026-06-02",
        "reason": "Personal matters"
    }')
REJECT_LEAVE_ID=$(echo "$RESPONSE" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)

# Test PUT /api/leaves/{id}/reject
echo "[8] PUT /api/leaves/$REJECT_LEAVE_ID/reject"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/leaves/$REJECT_LEAVE_ID/reject \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "rejectionReason": "Insufficient leave balance"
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

# Test GET /api/leaves/balance
echo "[9] GET /api/leaves/balance"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/leaves/balance \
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

# Test GET /api/leaves/my-leaves
echo "[10] GET /api/leaves/my-leaves"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" $BASE_URL/api/leaves/my-leaves \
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

# Test PUT /api/leaves/balance/{userId}
echo "[11] PUT /api/leaves/balance/1 (Update leave balance)"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X PUT $BASE_URL/api/leaves/balance/1 \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{
        "sickLeave": 15,
        "casualLeave": 20,
        "vacationLeave": 25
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

# Test DELETE /api/leaves/{id}
echo "[12] DELETE /api/leaves/$LEAVE_ID"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}\n" -X DELETE $BASE_URL/api/leaves/$LEAVE_ID \
    -H "Authorization: Bearer $TOKEN")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo "✓ PASS (HTTP $HTTP_CODE)"
else
    echo "✗ FAIL (HTTP $HTTP_CODE)"
fi
echo ""

echo "========================================="
echo "v4.0 Testing Complete!"
echo "========================================="
