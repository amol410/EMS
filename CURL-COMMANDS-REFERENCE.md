# Complete cURL Testing Reference for All 6 Versions

## How to Use This Guide

1. Start the backend for the version you want to test:
   ```bash
   cd Employee-Management-Portal-vX.X/backend
   mvn spring-boot:run
   ```

2. Open a new terminal and run the curl commands below

3. All APIs run on `http://localhost:8080`

---

## v1.0 - Basic Employee CRUD (No Authentication)

### List All Employees
```bash
curl http://localhost:8080/api/employees
```

### Get Single Employee
```bash
curl http://localhost:8080/api/employees/1
```

### Create Employee
```bash
curl -X POST http://localhost:8080/api/employees \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "John",
    "lastName": "Doe",
    "email": "john.doe@test.com",
    "phone": "1234567890",
    "position": "Developer",
    "salary": 60000
  }'
```

### Update Employee
```bash
curl -X PUT http://localhost:8080/api/employees/1 \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Jane",
    "lastName": "Doe",
    "email": "jane.doe@test.com",
    "phone": "0987654321",
    "position": "Senior Developer",
    "salary": 75000
  }'
```

### Delete Employee
```bash
curl -X DELETE http://localhost:8080/api/employees/1
```

### Search Employees
```bash
curl "http://localhost:8080/api/employees?search=John"
```

### Pagination
```bash
curl "http://localhost:8080/api/employees?page=0&size=10"
```

---

## v2.0 - JWT Authentication

### Register User (ADMIN)
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@test.com",
    "password": "admin123",
    "role": "ADMIN"
  }'
```

### Register User (EMPLOYEE)
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "employee",
    "email": "employee@test.com",
    "password": "emp123",
    "role": "EMPLOYEE"
  }'
```

### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'
```

**Save the token from the response!**

### List Employees (With Auth)
```bash
TOKEN="your-token-here"
curl http://localhost:8080/api/employees \
  -H "Authorization: Bearer $TOKEN"
```

### Create Employee (With Auth)
```bash
curl -X POST http://localhost:8080/api/employees \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Alice",
    "lastName": "Smith",
    "email": "alice@test.com",
    "phone": "1234567890",
    "position": "Manager",
    "salary": 80000
  }'
```

### Test Unauthorized Access (Should fail with 401/403)
```bash
curl http://localhost:8080/api/employees
```

---

## v3.0 - Departments

**Note:** All endpoints require authentication (use TOKEN from login)

### List All Departments
```bash
curl http://localhost:8080/api/departments \
  -H "Authorization: Bearer $TOKEN"
```

### Get Single Department
```bash
curl http://localhost:8080/api/departments/1 \
  -H "Authorization: Bearer $TOKEN"
```

### Create Department
```bash
curl -X POST http://localhost:8080/api/departments \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Engineering",
    "description": "Software Engineering Department"
  }'
```

### Update Department
```bash
curl -X PUT http://localhost:8080/api/departments/1 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Engineering & Technology",
    "description": "Updated description"
  }'
```

### Delete Department
```bash
curl -X DELETE http://localhost:8080/api/departments/1 \
  -H "Authorization: Bearer $TOKEN"
```

### Dashboard Statistics
```bash
curl http://localhost:8080/api/dashboard/stats \
  -H "Authorization: Bearer $TOKEN"
```

### Create Employee with Department
```bash
curl -X POST http://localhost:8080/api/employees \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Bob",
    "lastName": "Developer",
    "email": "bob@test.com",
    "phone": "1234567890",
    "position": "Software Developer",
    "departmentId": 1,
    "salary": 65000
  }'
```

---

## v4.0 - Leave Management

**Note:** All endpoints require authentication

### List All Leaves
```bash
curl http://localhost:8080/api/leaves \
  -H "Authorization: Bearer $TOKEN"
```

### Apply for Leave (SICK)
```bash
curl -X POST http://localhost:8080/api/leaves \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "leaveType": "SICK",
    "startDate": "2026-04-01",
    "endDate": "2026-04-03",
    "reason": "Medical checkup"
  }'
```

### Apply for Leave (VACATION)
```bash
curl -X POST http://localhost:8080/api/leaves \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "leaveType": "VACATION",
    "startDate": "2026-05-15",
    "endDate": "2026-05-20",
    "reason": "Family vacation"
  }'
```

### Apply for Leave (CASUAL)
```bash
curl -X POST http://localhost:8080/api/leaves \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "leaveType": "CASUAL",
    "startDate": "2026-06-10",
    "endDate": "2026-06-11",
    "reason": "Personal work"
  }'
```

### Get Pending Leaves (ADMIN/MANAGER only)
```bash
curl http://localhost:8080/api/leaves/pending \
  -H "Authorization: Bearer $TOKEN"
```

### Approve Leave (ADMIN/MANAGER only)
```bash
curl -X PUT http://localhost:8080/api/leaves/1/approve \
  -H "Authorization: Bearer $TOKEN"
```

### Reject Leave (ADMIN/MANAGER only)
```bash
curl -X PUT http://localhost:8080/api/leaves/2/reject \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "rejectionReason": "Insufficient leave balance"
  }'
```

### Get Leave Balance
```bash
curl http://localhost:8080/api/leaves/balance \
  -H "Authorization: Bearer $TOKEN"
```

### Get My Leaves
```bash
curl http://localhost:8080/api/leaves/my-leaves \
  -H "Authorization: Bearer $TOKEN"
```

### Update Leave Balance (ADMIN only)
```bash
curl -X PUT http://localhost:8080/api/leaves/balance/1 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "sickLeave": 15,
    "casualLeave": 20,
    "vacationLeave": 25
  }'
```

---

## v5.0 - Payroll Management

**Note:** All endpoints require authentication

### List All Payroll
```bash
curl http://localhost:8080/api/payroll \
  -H "Authorization: Bearer $TOKEN"
```

### Generate Payroll (ADMIN only)
```bash
curl -X POST http://localhost:8080/api/payroll/generate \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "month": 3,
    "year": 2026,
    "employeeIds": [1, 2, 3]
  }'
```

### Generate Payroll for All Employees
```bash
curl -X POST http://localhost:8080/api/payroll/generate \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "month": 3,
    "year": 2026,
    "employeeIds": []
  }'
```

### Filter Payroll by Month/Year
```bash
curl "http://localhost:8080/api/payroll?month=3&year=2026" \
  -H "Authorization: Bearer $TOKEN"
```

### Process Payroll (ADMIN only)
```bash
curl -X PUT http://localhost:8080/api/payroll/1/process \
  -H "Authorization: Bearer $TOKEN"
```

### Mark Payroll as Paid (ADMIN only)
```bash
curl -X PUT http://localhost:8080/api/payroll/1/pay \
  -H "Authorization: Bearer $TOKEN"
```

### Get My Payslips
```bash
curl http://localhost:8080/api/payroll/my-payslips \
  -H "Authorization: Bearer $TOKEN"
```

### Get Payroll Summary
```bash
curl http://localhost:8080/api/payroll/summary \
  -H "Authorization: Bearer $TOKEN"
```

### List Salary Revisions
```bash
curl http://localhost:8080/api/salary-revisions \
  -H "Authorization: Bearer $TOKEN"
```

### Create Salary Revision (ADMIN/MANAGER only)
```bash
curl -X POST http://localhost:8080/api/salary-revisions \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "employeeId": 1,
    "newSalary": 75000,
    "effectiveDate": "2026-04-01",
    "reason": "Performance increment"
  }'
```

### Get Single Salary Revision
```bash
curl http://localhost:8080/api/salary-revisions/1 \
  -H "Authorization: Bearer $TOKEN"
```

### Delete Salary Revision (ADMIN only)
```bash
curl -X DELETE http://localhost:8080/api/salary-revisions/1 \
  -H "Authorization: Bearer $TOKEN"
```

---

## v6.0 - Analytics & Performance Reviews

**Note:** All endpoints require authentication

### Get Analytics Summary
```bash
curl http://localhost:8080/api/analytics/summary \
  -H "Authorization: Bearer $TOKEN"
```

### List All Performance Reviews
```bash
curl http://localhost:8080/api/performance-reviews \
  -H "Authorization: Bearer $TOKEN"
```

### Get Single Performance Review
```bash
curl http://localhost:8080/api/performance-reviews/1 \
  -H "Authorization: Bearer $TOKEN"
```

### Create Performance Review (ADMIN/MANAGER only)
```bash
curl -X POST http://localhost:8080/api/performance-reviews \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "employeeId": 1,
    "reviewPeriod": "Q1 2026",
    "reviewDate": "2026-03-23",
    "rating": 5,
    "comments": "Excellent performance! Exceeded all expectations.",
    "goals": "Continue excellent work and mentor junior developers"
  }'
```

### Update Performance Review (ADMIN/MANAGER only)
```bash
curl -X PUT http://localhost:8080/api/performance-reviews/1 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "employeeId": 1,
    "reviewPeriod": "Q1 2026",
    "reviewDate": "2026-03-23",
    "rating": 5,
    "comments": "Outstanding performance!",
    "goals": "Lead major projects"
  }'
```

### Delete Performance Review (ADMIN only)
```bash
curl -X DELETE http://localhost:8080/api/performance-reviews/1 \
  -H "Authorization: Bearer $TOKEN"
```

### Get My Reviews
```bash
curl http://localhost:8080/api/performance-reviews/my-reviews \
  -H "Authorization: Bearer $TOKEN"
```

### Filter Reviews by Period
```bash
curl "http://localhost:8080/api/performance-reviews?period=Q1%202026" \
  -H "Authorization: Bearer $TOKEN"
```

### Filter Reviews by Rating
```bash
curl "http://localhost:8080/api/performance-reviews?rating=5" \
  -H "Authorization: Bearer $TOKEN"
```

### All Previous Features Work
v6.0 includes all features from v1.0 through v5.0, so you can test:
- Employees CRUD
- Departments CRUD
- Leave Management
- Payroll Management
- All previous endpoints

---

## Quick Test Workflow

### For v1.0 (No Auth)
```bash
# 1. Start backend
cd Employee-Management-Portal-v1.0/backend && mvn spring-boot:run

# 2. Test (in new terminal)
curl http://localhost:8080/api/employees
```

### For v2.0 - v6.0 (With Auth)
```bash
# 1. Start backend
cd Employee-Management-Portal-vX.X/backend && mvn spring-boot:run

# 2. Register & Login (in new terminal)
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","email":"admin@test.com","password":"admin123","role":"ADMIN"}'

TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}' | grep -o '"token":"[^"]*' | cut -d'"' -f4)

echo "Token: $TOKEN"

# 3. Test any endpoint
curl http://localhost:8080/api/employees \
  -H "Authorization: Bearer $TOKEN"
```

---

## Leave Types
- `SICK` - Sick leave
- `CASUAL` - Casual leave
- `VACATION` - Vacation leave
- `PERSONAL` - Personal leave

## User Roles
- `ADMIN` - Full access to all features
- `MANAGER` - Can manage employees, leaves, and reviews
- `EMPLOYEE` - Can view own data and apply for leaves

## Payroll Status
- `DRAFT` - Initial state
- `PROCESSED` - Ready for payment
- `PAID` - Payment completed

## Performance Review Ratings
- `1` - Poor
- `2` - Below Average
- `3` - Average
- `4` - Good
- `5` - Excellent
