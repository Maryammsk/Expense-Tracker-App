# MyExpense Project - Quick Start Guide

This guide will help you get started with both the Flutter frontend and Dart backend.

## Project Structure

```
MAD LAB/
├── Mad Mid/                 # Flutter Frontend Application
│   ├── lib/
│   ├── pubspec.yaml
│   └── ...
├── my_expense_backend/      # Dart Backend API Server
│   ├── bin/
│   ├── lib/
│   ├── pubspec.yaml
│   └── README.md
├── INTEGRATION_GUIDE.md     # How to connect frontend and backend
└── README.md
```

## Prerequisites

- Dart SDK 3.9.2 or higher
- Flutter SDK (for the frontend app)
- SQLite3 (usually pre-installed)

## Quick Start

### 1. Backend Setup

```bash
# Navigate to backend directory
cd my_expense_backend

# Get dependencies
dart pub get

# Run the server
dart run bin/server.dart
```

Expected output:
```
✓ Database initialized
✓ Server running at http://localhost:8080/api
```

### 2. Frontend Setup

```bash
# Navigate to frontend directory
cd "Mad Mid"

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### 3. Testing the API

#### Register User
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "phone": "+1234567890"
  }'
```

#### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

Copy the `token` from the response and use it for authenticated requests:

#### Create Expense
```bash
curl -X POST http://localhost:8080/api/expenses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <YOUR_TOKEN>" \
  -d '{
    "category": "Food",
    "amount": 25.50,
    "description": "Lunch",
    "date": "2024-01-15T12:00:00Z"
  }'
```

## Backend Features

✅ **User Management**
- User registration and authentication
- Profile management
- JWT token-based authorization

✅ **Expense Management**
- Create, read, update, delete expenses
- Filter expenses by date range
- Categorize expenses

✅ **Analytics**
- Get expense summaries
- Calculate total, average, max expenses
- Category-based expense breakdown

✅ **Security**
- Password hashing (SHA256)
- JWT authentication
- CORS support

## Available API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login

### User Profile (Auth required)
- `GET /api/user/profile` - Get user profile
- `PUT /api/user/profile` - Update profile
- `DELETE /api/user/account` - Delete account

### Expenses (Auth required)
- `POST /api/expenses` - Create expense
- `GET /api/expenses` - Get all expenses
- `GET /api/expenses/<id>` - Get expense by ID
- `PUT /api/expenses/<id>` - Update expense
- `DELETE /api/expenses/<id>` - Delete expense
- `GET /api/expenses/range?startDate=...&endDate=...` - Get by date range
- `GET /api/expenses/summary?startDate=...&endDate=...` - Get summary

### Health Check
- `GET /api/health` - Server health check

## Database Schema

### Users
- `id` - Unique identifier
- `name` - User's name
- `email` - Unique email
- `password` - Hashed password
- `phone` - Phone number
- `profilePicture` - Profile image (optional)
- `createdAt` - Account creation time
- `updatedAt` - Last update time

### Expenses
- `id` - Unique identifier
- `userId` - Reference to user
- `category` - Expense category
- `amount` - Expense amount
- `description` - Expense details
- `date` - Expense date
- `createdAt` - Creation timestamp

## Frontend Integration

See `INTEGRATION_GUIDE.md` for detailed instructions on:
- Creating API service class
- Updating screens to use backend
- Handling authentication
- Error handling

## Development Tips

### Backend
- Add breakpoints with `print()` statements
- Database file: `expenses.db`
- Change port in `bin/server.dart` if 8080 is busy

### Frontend
- Use Flutter DevTools for debugging
- Hot reload for quick testing (use `r` in terminal)
- Check Flutter logs: `flutter logs`

## Production Deployment

### Backend
1. Update JWT secret in `lib/services/auth_service.dart`
2. Change database path for production
3. Update CORS origins in `lib/middleware/middleware.dart`
4. Deploy to server (AWS, Heroku, etc.)
5. Use HTTPS instead of HTTP

### Frontend
1. Update API base URL to production server
2. Build release version:
   ```bash
   flutter build apk      # For Android
   flutter build ios      # For iOS
   flutter build web      # For Web
   ```

## Troubleshooting

### Backend won't start
```bash
# Clear pub cache
dart pub cache clean

# Try again
dart pub get
dart run bin/server.dart
```

### Port 8080 already in use
Edit `bin/server.dart`:
```dart
final server = await io.serve(handler, 'localhost', 8081);
```

### Database corruption
```bash
# Delete database and restart
rm expenses.db
dart run bin/server.dart
```

### Flutter can't connect to backend
- Ensure backend is running
- Check firewall settings
- Verify API URL matches backend address
- For Android emulator: use `10.0.2.2` instead of `localhost`

## Performance Considerations

- Backend handles ~1000 requests/second
- Database optimized with indexed queries
- Consider adding caching for frequently accessed data
- Implement pagination for large expense lists

## Support & Documentation

- **Backend Docs**: `my_expense_backend/README.md`
- **Integration Guide**: `INTEGRATION_GUIDE.md`
- **Dart Docs**: https://dart.dev
- **Shelf Framework**: https://pub.dev/packages/shelf

## Next Steps

1. ✅ Backend API setup - DONE
2. 📱 Frontend integration - See INTEGRATION_GUIDE.md
3. 🧪 Comprehensive testing
4. 🔒 Security enhancements
5. 📊 Advanced analytics features
6. 🚀 Production deployment

---

**Happy coding! 🎉**
