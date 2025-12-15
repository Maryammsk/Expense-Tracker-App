@echo off
REM MyExpense Backend Startup Script

echo.
echo ╔════════════════════════════════════════════╗
echo ║     MyExpense Backend Server Startup       ║
echo ╚════════════════════════════════════════════╝
echo.

REM Check if Dart is installed
dart --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Error: Dart SDK not found!
    echo Please install Dart SDK from https://dart.dev/get-dart
    pause
    exit /b 1
)

echo ✅ Dart SDK found
echo.

REM Navigate to backend directory
cd /d "%~dp0"
cd my_expense_backend

echo 📦 Installing dependencies...
call dart pub get
if %errorlevel% neq 0 (
    echo ❌ Failed to install dependencies
    pause
    exit /b 1
)

echo ✅ Dependencies installed
echo.

echo 🚀 Starting backend server...
echo.
echo Server will be available at: http://localhost:8080
echo API endpoints: http://localhost:8080/api
echo.
echo Press Ctrl+C to stop the server
echo.

call dart run bin/server.dart

pause
