#!/bin/bash

# Simple version tester for Windows
VERSION=$1
BASE_DIR="/c/Users/Admin/Desktop/Spring/Testing2"

if [ -z "$VERSION" ]; then
    echo "Usage: $0 <version>"
    echo "Example: $0 v1.0"
    exit 1
fi

echo "========================================="
echo "Testing $VERSION"
echo "========================================="

cd "$BASE_DIR/Employee-Management-Portal-$VERSION" || exit 1

# Start backend in background
echo "Starting backend..."
mvn spring-boot:run > backend.log 2>&1 &
BACKEND_PID=$!

echo "Backend PID: $BACKEND_PID"
echo "Waiting for backend to be ready (checking every 3 seconds)..."

# Wait for backend to start (max 90 seconds)
for i in {1..30}; do
    if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
        echo "✓ Backend is ready!"
        break
    fi
    if ! ps -p $BACKEND_PID > /dev/null 2>&1; then
        echo "✗ Backend process died. Check backend.log"
        cat backend.log
        exit 1
    fi
    echo "  Attempt $i/30..."
    sleep 3
done

# Check if backend is actually up
if ! curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
    echo "✗ Backend failed to start after 90 seconds"
    echo "Last 50 lines of backend.log:"
    tail -50 backend.log
    kill $BACKEND_PID 2>/dev/null
    exit 1
fi

echo ""
echo "Backend is running! Ready for tests."
echo "Backend PID: $BACKEND_PID"
echo ""
echo "Press Ctrl+C when done testing to stop the backend..."

# Keep script running
wait $BACKEND_PID
