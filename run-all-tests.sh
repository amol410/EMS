#!/bin/bash

echo "========================================="
echo "  TESTING ALL 6 VERSIONS SEQUENTIALLY"
echo "========================================="
echo ""
echo "This will test each version's backend API using curl commands."
echo "Each backend will be started, tested, and stopped before moving to the next."
echo ""

BASE_DIR="/c/Users/Admin/Desktop/Spring/Testing2"

# Function to start a version's backend
start_backend() {
    VERSION=$1
    echo "========================================="
    echo "Starting $VERSION backend..."
    echo "========================================="
    cd "$BASE_DIR/Employee-Management-Portal-$VERSION/backend"

    # Start backend in background with unique log file
    mvn spring-boot:run > "$BASE_DIR/backend-$VERSION.log" 2>&1 &
    BACKEND_PID=$!
    echo "  Backend PID: $BACKEND_PID"
    echo "  Log file: backend-$VERSION.log"

    # Wait for backend to be ready (max 150 seconds)
    echo "  Waiting for backend to start..."
    for i in {1..50}; do
        if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
            echo "  ✓ Backend is ready after $((i*3)) seconds!"
            echo ""
            return 0
        fi
        if ! ps -p $BACKEND_PID > /dev/null 2>&1; then
            echo "  ✗ Backend process died!"
            echo "  Last 30 lines of log:"
            tail -30 "$BASE_DIR/backend-$VERSION.log"
            return 1
        fi
        printf "."
        sleep 3
    done

    echo ""
    echo "  ✗ Backend failed to start after 150 seconds"
    echo "  Last 50 lines of log:"
    tail -50 "$BASE_DIR/backend-$VERSION.log"
    kill $BACKEND_PID 2>/dev/null
    return 1
}

# Function to stop backend
stop_backend() {
    VERSION=$1
    echo ""
    echo "Stopping $VERSION backend..."

    # Try multiple methods to stop Java
    pkill -f "spring-boot:run" 2>/dev/null
    taskkill //F //IM java.exe 2>/dev/null
    killall java 2>/dev/null

    # Wait a bit for cleanup
    sleep 5
    echo "Backend stopped."
    echo ""
}

# Test v1.0
if start_backend "v1.0"; then
    cd "$BASE_DIR"
    ./test-v1.0.sh
    stop_backend "v1.0"
else
    echo "✗ Skipping v1.0 tests (backend failed to start)"
    echo ""
fi
sleep 3

# Test v2.0
if start_backend "v2.0"; then
    cd "$BASE_DIR"
    ./test-v2.0.sh
    stop_backend "v2.0"
else
    echo "✗ Skipping v2.0 tests (backend failed to start)"
    echo ""
fi
sleep 3

# Test v3.0
if start_backend "v3.0"; then
    cd "$BASE_DIR"
    ./test-v3.0.sh
    stop_backend "v3.0"
else
    echo "✗ Skipping v3.0 tests (backend failed to start)"
    echo ""
fi
sleep 3

# Test v4.0
if start_backend "v4.0"; then
    cd "$BASE_DIR"
    ./test-v4.0.sh
    stop_backend "v4.0"
else
    echo "✗ Skipping v4.0 tests (backend failed to start)"
    echo ""
fi
sleep 3

# Test v5.0
if start_backend "v5.0"; then
    cd "$BASE_DIR"
    ./test-v5.0.sh
    stop_backend "v5.0"
else
    echo "✗ Skipping v5.0 tests (backend failed to start)"
    echo ""
fi
sleep 3

# Test v6.0
if start_backend "v6.0"; then
    cd "$BASE_DIR"
    ./test-v6.0.sh
    stop_backend "v6.0"
else
    echo "✗ Skipping v6.0 tests (backend failed to start)"
    echo ""
fi

echo "========================================="
echo "  ALL TESTING COMPLETE!"
echo "========================================="
echo ""
echo "Check backend-v*.log files for detailed backend logs."
