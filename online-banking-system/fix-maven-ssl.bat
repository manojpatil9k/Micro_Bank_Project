@echo off
echo ========================================
echo  Fixing Maven SSL Certificate Issue
echo ========================================
echo.

echo Step 1: Clearing corrupted Maven cache...
echo.

set MAVEN_HOME=%USERPROFILE%\.m2\repository

echo Deleting Spring Boot dependencies cache...
if exist "%MAVEN_HOME%\org\springframework\boot" (
    rmdir /s /q "%MAVEN_HOME%\org\springframework\boot"
    echo [OK] Cleared Spring Boot cache
) else (
    echo [INFO] Spring Boot cache not found
)

echo Deleting Spring Cloud dependencies cache...
if exist "%MAVEN_HOME%\org\springframework\cloud" (
    rmdir /s /q "%MAVEN_HOME%\org\springframework\cloud"
    echo [OK] Cleared Spring Cloud cache
) else (
    echo [INFO] Spring Cloud cache not found
)

echo.
echo Step 2: Testing Maven with new settings...
echo.

cd "%~dp0"
echo Using settings.xml from current directory
echo.

echo Attempting to download dependencies...
mvn dependency:resolve -s settings.xml

echo.
echo ========================================
echo  Fix Complete!
echo ========================================
echo.
echo If you still see SSL errors, try one of these:
echo.
echo Option 1: Update Java certificates
echo   - Download latest JDK
echo   - Or import Maven Central certificate
echo.
echo Option 2: Use corporate proxy settings
echo   - Add proxy configuration to settings.xml
echo.
echo Option 3: Use alternative repository
echo   - Already configured in settings.xml
echo.
echo Press any key to continue...
pause >nul
