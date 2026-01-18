@echo off
echo ========================================
echo  Online Banking System - Quick Start
echo ========================================
echo.

echo Checking prerequisites...
echo.

:: Check Java
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Java is not installed or not in PATH
    echo Please install Java 8 or higher
    pause
    exit /b 1
)
echo [OK] Java found

:: Check Maven
mvn -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Maven is not installed or not in PATH
    echo Please install Maven 3.6 or higher
    pause
    exit /b 1
)
echo [OK] Maven found

:: Check MySQL
mysql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] MySQL command not found
    echo Make sure MySQL is running on localhost:3306
    echo.
) else (
    echo [OK] MySQL found
)

echo.
echo ========================================
echo  Starting Backend Services
echo ========================================
echo.

echo Starting services in separate windows...
echo.

echo [1/6] Starting Eureka Server on port 8761...
start "Eureka Server" cmd /k "cd eureka-server && mvn spring-boot:run"
timeout /t 30 /nobreak

echo [2/6] Starting API Gateway on port 8080...
start "API Gateway" cmd /k "cd api-gateway && mvn spring-boot:run"
timeout /t 15 /nobreak

echo [3/6] Starting User Service on port 8081...
start "User Service" cmd /k "cd user-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [4/6] Starting Account Service on port 8082...
start "Account Service" cmd /k "cd account-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [5/6] Starting Transaction Service on port 8083...
start "Transaction Service" cmd /k "cd transaction-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [6/6] Starting Notification Service on port 8084...
start "Notification Service" cmd /k "cd notification-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo.
echo ========================================
echo  All Services Started!
echo ========================================
echo.
echo Services are starting in separate windows.
echo Please wait for all services to fully start.
echo.
echo You can check service registration at:
echo http://localhost:8761
echo.
echo Press any key to open Eureka Dashboard...
pause >nul
start http://localhost:8761

echo.
echo ========================================
echo  Next Steps
echo ========================================
echo.
echo 1. Wait for all services to register with Eureka
echo 2. Open a new terminal and run:
echo    cd banking-ui
echo    npm install
echo    ng serve
echo.
echo 3. Access the application at:
echo    http://localhost:4200
echo.
echo Press any key to exit...
pause >nul
