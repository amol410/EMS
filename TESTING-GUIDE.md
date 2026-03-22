# Testing Guide for All Versions

This guide explains how to test all 6 versions of the Employee Management Portal using curl commands.

## 📋 Prerequisites

- Java and Maven installed
- curl installed
- Port 8080 available

## 🚀 Quick Start

### Option 1: Test All Versions Automatically

```bash
./run-all-tests.sh
```

This will:
- Start each version's backend one by one
- Run comprehensive curl tests for each version
- Stop the backend and move to the next version
- Takes approximately 15-20 minutes to complete

### Option 2: Test Individual Versions

#### Step 1: Start the backend for the version you want to test

```bash
# Navigate to the version directory
cd Employee-Management-Portal-v1.0

# Start the backend
mvn spring-boot:run
```

#### Step 2: In a new terminal, run the corresponding test script

```bash
# For v1.0
./test-v1.0.sh

# For v2.0
./test-v2.0.sh

# For v3.0
./test-v3.0.sh

# For v4.0
./test-v4.0.sh

# For v5.0
./test-v5.0.sh

# For v6.0
./test-v6.0.sh
```

#### Step 3: Stop the backend when done

Press `Ctrl+C` in the terminal running the backend, then:

```bash
# On Windows
taskkill /F /IM java.exe

# On Linux/Mac
pkill -f spring-boot:run
```

## 📝 What Each Version Tests

### v1.0 - Basic Employee CRUD
- ✓ Health check
- ✓ GET /api/employees (List all employees)
- ✓ POST /api/employees (Create employee)
- ✓ GET /api/employees/{id} (Get single employee)
- ✓ PUT /api/employees/{id} (Update employee)
- ✓ GET /api/employees?search=Jane (Search employees)
- ✓ DELETE /api/employees/{id} (Delete employee)

### v2.0 - JWT Authentication
- ✓ POST /api/auth/register (Register ADMIN user)
- ✓ POST /api/auth/login (Login and get JWT token)
- ✓ GET /api/employees without auth (Should fail with 401/403)
- ✓ GET /api/employees with auth (Should succeed)
- ✓ POST /api/employees with auth (Create employee)
- ✓ PUT /api/employees/{id} with auth (Update employee)
- ✓ DELETE /api/employees/{id} with auth (Delete employee)
- ✓ POST /api/auth/register (Register EMPLOYEE user)
- ✓ POST /api/auth/login (Login as EMPLOYEE)

### v3.0 - Departments
- ✓ GET /api/departments (List all departments)
- ✓ POST /api/departments (Create Engineering dept)
- ✓ POST /api/departments (Create HR dept)
- ✓ GET /api/departments/{id} (Get single department)
- ✓ PUT /api/departments/{id} (Update department)
- ✓ GET /api/dashboard/stats (Dashboard statistics)
- ✓ POST /api/employees (With department assignment)
- ✓ GET /api/employees (With department info)
- ✓ DELETE /api/departments/{id} (Delete department)

### v4.0 - Leave Management
- ✓ GET /api/leaves (List all leaves)
- ✓ POST /api/leaves (Apply for SICK leave)
- ✓ POST /api/leaves (Apply for VACATION leave)
- ✓ GET /api/leaves/pending (Get pending leaves)
- ✓ PUT /api/leaves/{id}/approve (Approve leave)
- ✓ PUT /api/leaves/{id}/reject (Reject leave)
- ✓ GET /api/leaves/balance (Get leave balance)
- ✓ GET /api/leaves/my-leaves (Get my leaves)
- ✓ PUT /api/leaves/balance/{userId} (Update leave balance)
- ✓ DELETE /api/leaves/{id} (Delete leave)

### v5.0 - Payroll Management
- ✓ GET /api/payroll (List all payroll)
- ✓ POST /api/payroll/generate (Generate payroll for March 2026)
- ✓ GET /api/payroll?month=3&year=2026 (Filter by month/year)
- ✓ PUT /api/payroll/{id}/process (Process payroll)
- ✓ PUT /api/payroll/{id}/pay (Mark as paid)
- ✓ GET /api/payroll/my-payslips (Get my payslips)
- ✓ GET /api/salary-revisions (List salary revisions)
- ✓ POST /api/salary-revisions (Create salary revision)
- ✓ GET /api/salary-revisions/{id} (Get single revision)
- ✓ GET /api/payroll/summary (Payroll summary)
- ✓ DELETE /api/salary-revisions/{id} (Delete revision)

### v6.0 - Analytics & Performance Reviews
- ✓ GET /api/analytics/summary (Analytics dashboard data)
- ✓ GET /api/performance-reviews (List all reviews)
- ✓ POST /api/performance-reviews (Create 5-star review)
- ✓ POST /api/performance-reviews (Create 4-star review)
- ✓ GET /api/performance-reviews/{id} (Get single review)
- ✓ GET /api/performance-reviews/my-reviews (Get my reviews)
- ✓ GET /api/performance-reviews?period=Q1 2026 (Filter by period)
- ✓ GET /api/performance-reviews?rating=5 (Filter by rating)
- ✓ PUT /api/performance-reviews/{id} (Update review)
- ✓ Backwards compatibility tests (all previous features)
- ✓ DELETE /api/performance-reviews/{id} (Delete review)
- ✓ GET /api/analytics/summary (After creating reviews)

## 🔧 Manual Testing

You can also test individual endpoints manually. Here are some examples:

### Example: Testing v2.0 Authentication

```bash
# 1. Register a user
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@test.com",
    "password": "admin123",
    "role": "ADMIN"
  }'

# 2. Login to get a token
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'

# 3. Use the token to access protected endpoints
TOKEN="your-token-here"
curl http://localhost:8080/api/employees \
  -H "Authorization: Bearer $TOKEN"
```

### Example: Testing v6.0 Performance Reviews

```bash
# Create a performance review
curl -X POST http://localhost:8080/api/performance-reviews \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "employeeId": 1,
    "reviewPeriod": "Q1 2026",
    "reviewDate": "2026-03-23",
    "rating": 5,
    "comments": "Excellent performance!",
    "goals": "Continue excellent work"
  }'

# Get analytics summary
curl http://localhost:8080/api/analytics/summary \
  -H "Authorization: Bearer $TOKEN"
```

## 🐛 Troubleshooting

### Backend won't start
- Check if port 8080 is already in use: `netstat -ano | findstr :8080`
- Kill existing Java processes: `taskkill /F /IM java.exe`
- Check backend logs in the version directory: `tail -f backend.log`

### Tests fail with connection refused
- Make sure the backend is running
- Wait a few more seconds for the backend to fully start
- Check if you can access http://localhost:8080/actuator/health in your browser

### Authentication tests fail
- Make sure you're using the correct token
- Tokens may expire after some time
- Try registering and logging in again

## 📊 Expected Results

All tests should pass (HTTP 200, 201, or 204 for successful operations).

For v2.0+, unauthorized requests should fail with HTTP 401 or 403, which is expected and counted as a pass.

## 🎯 Summary

- **v1.0**: 7 tests - Basic CRUD operations
- **v2.0**: 10 tests - JWT authentication & authorization
- **v3.0**: 11 tests - Department management
- **v4.0**: 12 tests - Leave management system
- **v5.0**: 14 tests - Payroll processing
- **v6.0**: 15 tests - Analytics & performance reviews

**Total**: 69 comprehensive endpoint tests across all 6 versions
