# 🔌 MyExpense API - Quick Reference

## 📍 Base URL
```
http://localhost:8080/api
```

## 🔐 Authentication
- Public endpoints: No auth required
- Protected endpoints: Require `Authorization: Bearer <token>` header

---

## 📋 All Endpoints

### 🔑 Authentication (Public)

#### Register User
```
POST /api/auth/register

Body:
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "phone": "+1234567890"
}

Response (201):
{
  "success": true,
  "message": "User registered successfully",
  "userId": "uuid"
}
```

#### Login User
```
POST /api/auth/login

Body:
{
  "email": "john@example.com",
  "password": "password123"
}

Response (200):
{
  "success": true,
  "message": "Login successful",
  "token": "jwt-token",
  "user": { ... }
}
```

---

### 👤 User Profile (Protected)

#### Get Profile
```
GET /api/user/profile

Headers:
Authorization: Bearer <token>

Response (200):
{
  "id": "uuid",
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+1234567890",
  "profilePicture": "base64",
  "createdAt": "2024-01-15T10:00:00Z",
  "updatedAt": "2024-01-15T10:00:00Z"
}
```

#### Update Profile
```
PUT /api/user/profile

Headers:
Authorization: Bearer <token>
Content-Type: application/json

Body:
{
  "name": "Jane Doe",
  "phone": "+0987654321",
  "profilePicture": "base64"
}

Response (200): Updated user object
```

#### Delete Account
```
DELETE /api/user/account

Headers:
Authorization: Bearer <token>

Response (200):
{
  "message": "Account deleted successfully"
}
```

---

### 💰 Expenses (Protected)

#### Create Expense
```
POST /api/expenses

Headers:
Authorization: Bearer <token>
Content-Type: application/json

Body:
{
  "category": "Food",
  "amount": 25.50,
  "description": "Lunch",
  "date": "2024-01-15T12:00:00Z"
}

Response (200):
{
  "id": "uuid",
  "userId": "uuid",
  "category": "Food",
  "amount": 25.50,
  "description": "Lunch",
  "date": "2024-01-15T12:00:00Z",
  "createdAt": "2024-01-15T10:00:00Z"
}
```

#### Get All Expenses
```
GET /api/expenses

Headers:
Authorization: Bearer <token>

Response (200):
[
  { expense object },
  { expense object },
  ...
]
```

#### Get Single Expense
```
GET /api/expenses/{expenseId}

Headers:
Authorization: Bearer <token>

Response (200): Single expense object
```

#### Update Expense
```
PUT /api/expenses/{expenseId}

Headers:
Authorization: Bearer <token>
Content-Type: application/json

Body: (all fields optional)
{
  "category": "Transport",
  "amount": 10.00,
  "description": "Taxi ride",
  "date": "2024-01-15T14:00:00Z"
}

Response (200): Updated expense object
```

#### Delete Expense
```
DELETE /api/expenses/{expenseId}

Headers:
Authorization: Bearer <token>

Response (200):
{
  "message": "Expense deleted successfully"
}
```

#### Get Expenses by Date Range
```
GET /api/expenses/range?startDate=2024-01-01T00:00:00Z&endDate=2024-01-31T23:59:59Z

Headers:
Authorization: Bearer <token>

Response (200):
[
  { expense object },
  { expense object },
  ...
]
```

#### Get Expense Summary
```
GET /api/expenses/summary?startDate=2024-01-01T00:00:00Z&endDate=2024-01-31T23:59:59Z

Headers:
Authorization: Bearer <token>

Response (200):
{
  "userId": "uuid",
  "totalExpense": 500.00,
  "averageExpense": 50.00,
  "maxExpense": 150.00,
  "maxExpenseCategory": "Entertainment",
  "expenseCount": 10,
  "categoryTotal": {
    "Food": 200.00,
    "Entertainment": 150.00,
    "Transport": 150.00
  },
  "startDate": "2024-01-01T00:00:00Z",
  "endDate": "2024-01-31T23:59:59Z"
}
```

---

### 🏥 Utilities

#### Health Check
```
GET /api/health

Response (200):
{
  "status": "healthy"
}
```

---

## 🔄 Common Workflows

### 1. Register & Login Flow
```bash
# Step 1: Register
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "User",
    "email": "user@test.com",
    "password": "pass123",
    "phone": "+1234567890"
  }'

# Step 2: Login and save token
TOKEN=$(curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@test.com",
    "password": "pass123"
  }' | jq -r '.token')

echo "Token: $TOKEN"
```

### 2. Add & View Expenses
```bash
# Add expense
curl -X POST http://localhost:8080/api/expenses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "category": "Food",
    "amount": 25.50,
    "description": "Lunch",
    "date": "2024-01-15T12:00:00Z"
  }'

# View all expenses
curl http://localhost:8080/api/expenses \
  -H "Authorization: Bearer $TOKEN"

# Get summary
curl "http://localhost:8080/api/expenses/summary?startDate=2024-01-01T00:00:00Z&endDate=2024-01-31T23:59:59Z" \
  -H "Authorization: Bearer $TOKEN"
```

### 3. Update Profile
```bash
curl -X PUT http://localhost:8080/api/user/profile \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "name": "Updated Name",
    "phone": "+0987654321"
  }'
```

---

## ✅ Status Codes

| Code | Meaning |
|------|---------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 500 | Server Error |

---

## 🔒 Error Responses

### Missing Auth
```json
{
  "error": "Missing or invalid authorization header"
}
```

### Invalid Token
```json
{
  "error": "Invalid or expired token"
}
```

### Bad Request
```json
{
  "error": "Invalid request"
}
```

---

## 💡 Pro Tips

1. **Save token from login** - Use it for all protected requests
2. **Use date format**: ISO 8601 (e.g., `2024-01-15T12:00:00Z`)
3. **Check server health** - `GET /api/health` before testing
4. **Test with Postman** - Import these endpoints for easier testing
5. **Keep API URL** - Update to production URL when deploying

---

## 🧪 Test Data

### Sample User
```json
{
  "name": "Test User",
  "email": "test@example.com",
  "password": "test123",
  "phone": "+1234567890"
}
```

### Sample Expense
```json
{
  "category": "Food",
  "amount": 25.50,
  "description": "Lunch at restaurant",
  "date": "2024-01-15T12:00:00Z"
}
```

### Sample Date Range
```
Start: 2024-01-01T00:00:00Z
End: 2024-01-31T23:59:59Z
```

---

## 📱 Testing Tools

- **cURL** - Command line
- **Postman** - GUI tool
- **Thunder Client** - VS Code extension
- **REST Client** - VS Code extension
- **Insomnia** - GUI tool

---

## 📊 Example Request/Response

### Request
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "phone": "+1234567890"
  }'
```

### Response
```json
{
  "success": true,
  "message": "User registered successfully",
  "userId": "550e8400-e29b-41d4-a716-446655440000"
}
```

---

## 🔗 Related Documentation

- **Full API Docs**: `my_expense_backend/README.md`
- **Integration Guide**: `INTEGRATION_GUIDE.md`
- **Backend Summary**: `BACKEND_SUMMARY.md`
- **Documentation Index**: `DOCUMENTATION_INDEX.md`

---

**Last Updated**: December 10, 2025
**API Version**: 1.0.0
**Server**: Dart Shelf Framework
