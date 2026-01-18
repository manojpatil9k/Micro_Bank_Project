@echo off
echo ========================================
echo  Quick Service Status Check
echo ========================================
echo.

echo Checking services...
echo.

REM Check Eureka Server
curl -s http://localhost:8761 >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Eureka Server - Port 8761
) else (
    echo [DOWN] Eureka Server - Port 8761
)

REM Check API Gateway
curl -s http://localhost:8080/actuator/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] API Gateway - Port 8080
) else (
    echo [DOWN] API Gateway - Port 8080
)

REM Check User Service
curl -s http://localhost:8081/actuator/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] User Service - Port 8081
) else (
    echo [DOWN] User Service - Port 8081
)

REM Check Account Service
curl -s http://localhost:8082/actuator/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Account Service - Port 8082
) else (
    echo [DOWN] Account Service - Port 8082
)

REM Check Transaction Service
curl -s http://localhost:8083/actuator/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Transaction Service - Port 8083
) else (
    echo [DOWN] Transaction Service - Port 8083
)

REM Check Notification Service
curl -s http://localhost:8084/actuator/health >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Notification Service - Port 8084
) else (
    echo [DOWN] Notification Service - Port 8084
)

echo.
echo ========================================
echo Check complete!
echo.
echo For detailed check, run: .\check-services.ps1
echo ========================================
pause
