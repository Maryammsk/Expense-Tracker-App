# MyExpense Backend API

A Dart backend API for the MyExpense Flutter expense tracking application built with Shelf framework.

## Features

- User authentication and registration
- JWT token-based authorization
- Expense CRUD operations
- Expense analytics and summaries
- User profile management
- Date range filtering
- Category-based expense tracking

## Technology Stack

- **Framework**: Shelf (Dart web framework)
- **Database**: SQLite3
- **Authentication**: JWT (dart_jsonwebtoken)
- **UUID**: For generating unique IDs
- **Security**: SHA256 password hashing

## Project Structure

```
my_expense_backend/
├── bin/
│   └── server.dart              # Main server entry point
├── lib/
│   ├── models/
│   │   ├── user.dart            # User model
│   │   ├── expense.dart         # Expense model
│   │   ├── expense_summary.dart # Summary model
│   │   └── models.dart          # Models export
│   ├── controllers/
│   │   ├── auth_controller.dart      # Authentication endpoints
│   │   ├── expense_controller.dart   # Expense endpoints
│   │   ├── user_controller.dart      # User profile endpoints
│   │   └── controllers.dart          # Controllers export
│   ├── services/
│   │   ├── database_service.dart # SQLite database operations
│   │   ├── auth_service.dart     # Authentication logic
│   │   └── services.dart         # Services export
│   ├── middleware/
│   │   └── middleware.dart       # CORS, Auth, Logger middleware
│   └── routes/
│       └── routes.dart           # API route definitions
├── pubspec.yaml                  # Dependencies
└── README.md                     # This file
```

## Setup Instructions

### Prerequisites

- Dart SDK 3.9.2 or higher
- SQLite3 (usually pre-installed)

### Installation

1. Navigate to the project directory:
```bash
cd my_expense_backend
```

2. Get dependencies:
```bash
dart pub get
```

3. Run the server:
```bash
dart run bin/server.dart
```

The server will start at `http://localhost:8080`

## API Documentation

### Authentication Endpoints

#### Register User
- **Endpoint**: `POST /api/auth/register`
- **Description**: Create a new user account
- **Body**:
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "phone": "+1234567890"
}
```
- **Response**:
```json
{
  "success": true,
  "message": "User registered successfully",
  "userId": "uuid-string"
}
```

#### Login User
- **Endpoint**: `POST /api/auth/login`
- **Description**: Authenticate user and get JWT token
- **Body**:
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```
- **Response**:
```json
{
  "success": true,
  "message": "Login successful",
  "token": "jwt-token-string",
  "user": {
    "id": "uuid",
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "+1234567890",
    "profilePicture": "",
    "createdAt": "2024-01-01T10:00:00.000Z",
    "updatedAt": "2024-01-01T10:00:00.000Z"
  }
}
```

### User Profile Endpoints (Requires Auth)

#### Get Profile
- **Endpoint**: `GET /api/user/profile`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: User object

#### Update Profile
- **Endpoint**: `PUT /api/user/profile`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "name": "Jane Doe",
  "phone": "+0987654321",
  "profilePicture": "base64-encoded-image"
}
```
- **Response**: Updated user object

#### Delete Account
- **Endpoint**: `DELETE /api/user/account`
- **Headers**: `Authorization: Bearer <token>`
- **Response**:
```json
{
  "message": "Account deleted successfully"
}
```

### Expense Endpoints (Requires Auth)

#### Create Expense
- **Endpoint**: `POST /api/expenses`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "category": "Food",
  "amount": 25.50,
  "description": "Lunch with team",
  "date": "2024-01-15T12:00:00Z"
}
```
- **Response**: Created expense object

#### Get All Expenses
- **Endpoint**: `GET /api/expenses`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: Array of expense objects

#### Get Expense by ID
- **Endpoint**: `GET /api/expenses/<id>`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: Expense object

#### Update Expense
- **Endpoint**: `PUT /api/expenses/<id>`
- **Headers**: `Authorization: Bearer <token>`
- **Body**: (Same as create, all fields optional)
- **Response**: Updated expense object

#### Delete Expense
- **Endpoint**: `DELETE /api/expenses/<id>`
- **Headers**: `Authorization: Bearer <token>`
- **Response**:
```json
{
  "message": "Expense deleted successfully"
}
```

#### Get Expenses by Date Range
- **Endpoint**: `GET /api/expenses/range?startDate=2024-01-01T00:00:00Z&endDate=2024-01-31T23:59:59Z`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: Array of expenses within date range

#### Get Expense Summary
- **Endpoint**: `GET /api/expenses/summary?startDate=2024-01-01T00:00:00Z&endDate=2024-01-31T23:59:59Z`
- **Headers**: `Authorization: Bearer <token>`
- **Response**:
```json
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

### Health Check

#### Server Health
- **Endpoint**: `GET /api/health`
- **Response**:
```json
{
  "status": "healthy"
}
```

## Database Schema

### Users Table
```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  phone TEXT NOT NULL,
  profilePicture TEXT,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL
)
```

### Expenses Table
```sql
CREATE TABLE expenses (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL,
  category TEXT NOT NULL,
  amount REAL NOT NULL,
  description TEXT NOT NULL,
  date TEXT NOT NULL,
  createdAt TEXT NOT NULL,
  FOREIGN KEY (userId) REFERENCES users(id)
)
```

## Environment Configuration

### Development
- Server: localhost:8080
- Database: expenses.db (local SQLite)
- Secret Key: 'your-secret-key-change-in-production'

### Production
Update the following in `lib/services/auth_service.dart`:
```dart
static const String _secretKey = 'your-production-secret-key';
```

## Security Notes

1. **Change JWT Secret**: Update `_secretKey` in `AuthService` for production
2. **Password Hashing**: Uses SHA256. Consider bcrypt for production
3. **CORS**: Currently allows all origins. Restrict in production
4. **HTTPS**: Use HTTPS in production
5. **Token Expiry**: Tokens expire after 30 days

## Testing the API

### Using cURL

Register:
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

Login:
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

Create Expense:
```bash
curl -X POST http://localhost:8080/api/expenses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <your-token>" \
  -d '{
    "category": "Food",
    "amount": 25.50,
    "description": "Lunch",
    "date": "2024-01-15T12:00:00Z"
  }'
```

## Troubleshooting

### Port Already in Use
Change the port in `bin/server.dart`:
```dart
final server = await io.serve(handler, 'localhost', 8081);
```

### Database Issues
Delete `expenses.db` and restart the server to reset the database.

### Authentication Errors
1. Ensure token is sent in Authorization header
2. Token format: `Bearer <token>`
3. Check token hasn't expired (30 days)

## Dependencies

- `shelf`: ^1.4.2 - Web framework
- `shelf_router`: ^1.1.5 - Routing
- `shelf_cors_headers`: ^0.1.3 - CORS support
- `dart_jsonwebtoken`: ^2.10.0 - JWT handling
- `crypto`: ^3.0.3 - Password hashing
- `sqlite3`: ^2.1.1 - Database
- `pool`: ^1.5.1 - Connection pooling
- `uuid`: ^4.0.0 - UUID generation

## Contributing

This is a backend for the MyExpense Flutter application.

## License

Copyright © 2024. All rights reserved.
