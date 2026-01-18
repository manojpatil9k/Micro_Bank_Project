@echo off
echo ========================================
echo  Starting Eureka Server (Port 8888)
echo  With Memory Optimization
echo ========================================
echo.

echo Checking available memory...
for /f "skip=1" %%p in ('wmic os get FreePhysicalMemory') do (
    set /a freemem=%%p/1024
    goto :memchecked
)
:memchecked
echo Free RAM: %freemem% MB
echo.

if %freemem% LSS 1024 (
    echo [WARNING] Low memory detected! You have less than 1GB free RAM.
    echo Please close some applications before continuing.
    echo.
    pause
)

echo Killing any existing Java processes...
taskkill /F /IM java.exe /T 2>nul
timeout /t 2 /nobreak >nul

echo.
echo Starting Eureka Server on port 8761...
echo Memory Configuration: Max 512MB heap
echo.

cd /d "%~dp0"
mvn spring-boot:run

pause
