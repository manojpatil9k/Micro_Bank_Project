#!/bin/bash

echo "========================================"
echo " Online Banking System - Quick Start"
echo "========================================"
echo ""

echo "Checking prerequisites..."
echo ""

# Check Java
if ! command -v java &> /dev/null; then
    echo "[ERROR] Java is not installed or not in PATH"
    echo "Please install Java 8 or higher"
    exit 1
fi
echo "[OK] Java found"

# Check Maven
if ! command -v mvn &> /dev/null; then
    echo "[ERROR] Maven is not installed or not in PATH"
    echo "Please install Maven 3.6 or higher"
    exit 1
fi
echo "[OK] Maven found"

# Check MySQL
if ! command -v mysql &> /dev/null; then
    echo "[WARNING] MySQL command not found"
    echo "Make sure MySQL is running on localhost:3306"
    echo ""
else
    echo "[OK] MySQL found"
fi

echo ""
echo "========================================"
echo " Starting Backend Services"
echo "========================================"
echo ""

echo "Starting services in background..."
echo ""

echo "[1/6] Starting Eureka Server on port 8761..."
cd eureka-server
mvn spring-boot:run > ../logs/eureka.log 2>&1 &
cd ..
sleep 30

echo "[2/6] Starting API Gateway on port 8080..."
cd api-gateway
mvn spring-boot:run > ../logs/gateway.log 2>&1 &
cd ..
sleep 15

echo "[3/6] Starting User Service on port 8081..."
cd user-service
mvn spring-boot:run > ../logs/user.log 2>&1 &
cd ..
sleep 10

echo "[4/6] Starting Account Service on port 8082..."
cd account-service
mvn spring-boot:run > ../logs/account.log 2>&1 &
cd ..
sleep 10

echo "[5/6] Starting Transaction Service on port 8083..."
cd transaction-service
mvn spring-boot:run > ../logs/transaction.log 2>&1 &
cd ..
sleep 10

echo "[6/6] Starting Notification Service on port 8084..."
cd notification-service
mvn spring-boot:run > ../logs/notification.log 2>&1 &
cd ..
sleep 10

echo ""
echo "========================================"
echo " All Services Started!"
echo "========================================"
echo ""
echo "Services are running in background."
echo "Logs are available in the 'logs' directory."
echo ""
echo "You can check service registration at:"
echo "http://localhost:8761"
echo ""
echo "========================================"
echo " Next Steps"
echo "========================================"
echo ""
echo "1. Wait for all services to register with Eureka"
echo "2. Open a new terminal and run:"
echo "   cd banking-ui"
echo "   npm install"
echo "   ng serve"
echo ""
echo "3. Access the application at:"
echo "   http://localhost:4200"
echo ""
