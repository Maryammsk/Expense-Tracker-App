#!/bin/bash

# MyExpense Backend Startup Script for Linux/macOS

echo ""
echo "╔════════════════════════════════════════════╗"
echo "║     MyExpense Backend Server Startup       ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Check if Dart is installed
if ! command -v dart &> /dev/null; then
    echo "❌ Error: Dart SDK not found!"
    echo "Please install Dart SDK from https://dart.dev/get-dart"
    exit 1
fi

echo "✅ Dart SDK found"
echo ""

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Navigate to backend directory
cd "$SCRIPT_DIR/my_expense_backend"

echo "📦 Installing dependencies..."
dart pub get
if [ $? -ne 0 ]; then
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo "✅ Dependencies installed"
echo ""

echo "🚀 Starting backend server..."
echo ""
echo "Server will be available at: http://localhost:8080"
echo "API endpoints: http://localhost:8080/api"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

dart run bin/server.dart
