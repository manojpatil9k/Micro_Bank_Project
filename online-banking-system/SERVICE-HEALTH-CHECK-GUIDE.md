# Service Health Check Guide

## 🔍 How to Check Which Services Are Down

### Method 1: Eureka Dashboard (Easiest - Visual)

**Step 1: Open Eureka Dashboard**
```
http://localhost:8761
```

**Step 2: Check "Instances currently registered with Eureka" section**

✅ **Services UP** - Will appear in the list:
```
Application         AMIs        Availability Zones      Status
API-GATEWAY         n/a (1)     (1) (UP)
USER-SERVICE        n/a (1)     (1) (UP)
ACCOUNT-SERVICE     n/a (1)     (1) (UP)
TRANSACTION-SERVICE n/a (1)     (1) (UP)
NOTIFICATION-SERVICE n/a (1)    (1) (UP)
```

❌ **Services DOWN** - Will NOT appear in the list

**Expected Services:**
1. API-GATEWAY
2. USER-SERVICE
3. ACCOUNT-SERVICE
4. TRANSACTION-SERVICE
5. NOTIFICATION-SERVICE

**Note**: Eureka Server itself won't appear (it doesn't register with itself)

---

### Method 2: Direct Health Check URLs

**Check each service individually:**

#### Eureka Server
```bash
# Browser or curl
http://localhost:8761

# Expected: Eureka Dashboard loads
# If down: Connection refused or timeout
```

#### API Gateway
```bash
http://localhost:8080/actuator/health

# Expected Response:
{"status":"UP"}

# If down: Connection refused
```

#### User Service
```bash
http://localhost:8081/actuator/health

# Expected Response:
{"status":"UP"}
```

#### Account Service
```bash
http://localhost:8082/actuator/health

# Expected Response:
{"status":"UP"}
```

#### Transaction Service
```bash
http://localhost:8083/actuator/health

# Expected Response:
{"status":"UP"}
```

#### Notification Service
```bash
http://localhost:8084/actuator/health

# Expected Response:
{"status":"UP"}
```

---

### Method 3: PowerShell Script (Automated Check)

**Create a script to check all services:**

```powershell
# check-services.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Checking Banking System Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$services = @(
    @{Name="Eureka Server"; Port=8761; Path="/"},
    @{Name="API Gateway"; Port=8080; Path="/actuator/health"},
    @{Name="User Service"; Port=8081; Path="/actuator/health"},
    @{Name="Account Service"; Port=8082; Path="/actuator/health"},
    @{Name="Transaction Service"; Port=8083; Path="/actuator/health"},
    @{Name="Notification Service"; Port=8084; Path="/actuator/health"}
)

$upCount = 0
$downCount = 0

foreach ($service in $services) {
    $url = "http://localhost:$($service.Port)$($service.Path)"
    
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "[✓] $($service.Name) - UP (Port $($service.Port))" -ForegroundColor Green
            $upCount++
        }
    }
    catch {
        Write-Host "[✗] $($service.Name) - DOWN (Port $($service.Port))" -ForegroundColor Red
        $downCount++
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Summary: $upCount UP | $downCount DOWN" -ForegroundColor $(if ($downCount -eq 0) { "Green" } else { "Yellow" })
Write-Host "========================================" -ForegroundColor Cyan
```

**Run the script:**
```powershell
cd F:\Interview-Preparation\online-banking-system
.\check-services.ps1
```

---

### Method 4: Check Running Java Processes

**PowerShell command:**
```powershell
# Check all Java processes
Get-Process java -ErrorAction SilentlyContinue | 
    Select-Object Id, ProcessName, 
    @{Name="Memory(MB)";Expression={[math]::Round($_.WorkingSet64/1MB,2)}},
    @{Name="CPU(s)";Expression={$_.CPU}},
    StartTime

# If no output: No Java processes running (all services down)
```

**Count Java processes:**
```powershell
$javaCount = (Get-Process java -ErrorAction SilentlyContinue).Count
Write-Host "Java processes running: $javaCount"
Write-Host "Expected: 6 (for all services)"
```

---

### Method 5: Check Ports in Use

**Check which ports are listening:**
```powershell
# Check all banking system ports
$ports = @(8761, 8080, 8081, 8082, 8083, 8084)

Write-Host "Port Status Check:" -ForegroundColor Cyan
Write-Host ""

foreach ($port in $ports) {
    $connection = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
    
    if ($connection) {
        $serviceName = switch ($port) {
            8761 { "Eureka Server" }
            8080 { "API Gateway" }
            8081 { "User Service" }
            8082 { "Account Service" }
            8083 { "Transaction Service" }
            8084 { "Notification Service" }
        }
        Write-Host "[✓] Port $port - $serviceName is UP" -ForegroundColor Green
    }
    else {
        $serviceName = switch ($port) {
            8761 { "Eureka Server" }
            8080 { "API Gateway" }
            8081 { "User Service" }
            8082 { "Account Service" }
            8083 { "Transaction Service" }
            8084 { "Notification Service" }
        }
        Write-Host "[✗] Port $port - $serviceName is DOWN" -ForegroundColor Red
    }
}
```

---

### Method 6: Using curl (Command Line)

**Windows (PowerShell):**
```powershell
# Check Eureka
curl http://localhost:8761 -UseBasicParsing

# Check API Gateway
curl http://localhost:8080/actuator/health -UseBasicParsing

# Check User Service
curl http://localhost:8081/actuator/health -UseBasicParsing

# Check Account Service
curl http://localhost:8082/actuator/health -UseBasicParsing

# Check Transaction Service
curl http://localhost:8083/actuator/health -UseBasicParsing

# Check Notification Service
curl http://localhost:8084/actuator/health -UseBasicParsing
```

**If curl is not available, use Invoke-WebRequest:**
```powershell
Invoke-WebRequest -Uri http://localhost:8761 -UseBasicParsing
```

---

### Method 7: Check Service Logs/Console

**In STS/Eclipse:**
1. Look at the **Console** tab
2. Each running service has its own console
3. Check for errors or "Started [ServiceName]Application" message

**Console indicators:**

✅ **Service is UP:**
```
Started EurekaServerApplication in 15.234 seconds
Tomcat started on port(s): 8761
```

❌ **Service is DOWN:**
- No console output
- Console shows errors
- "Address already in use" error
- "Connection refused" errors

---

### Method 8: Comprehensive Health Check Script

**Save as `check-all-services.ps1`:**

```powershell
# Comprehensive Service Health Check

param(
    [switch]$Detailed
)

function Test-ServiceHealth {
    param($Name, $Port, $Path = "/actuator/health")
    
    $url = "http://localhost:$Port$Path"
    $result = @{
        Name = $Name
        Port = $Port
        Status = "DOWN"
        ResponseTime = 0
        Details = ""
    }
    
    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        $stopwatch.Stop()
        
        $result.Status = "UP"
        $result.ResponseTime = $stopwatch.ElapsedMilliseconds
        
        if ($Detailed -and $Path -eq "/actuator/health") {
            $health = $response.Content | ConvertFrom-Json
            $result.Details = $health.status
        }
    }
    catch {
        $result.Details = $_.Exception.Message
    }
    
    return $result
}

# Clear screen
Clear-Host

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     Online Banking System - Service Health Check          ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Define services
$services = @(
    @{Name="Eureka Server"; Port=8761; Path="/"},
    @{Name="API Gateway"; Port=8080; Path="/actuator/health"},
    @{Name="User Service"; Port=8081; Path="/actuator/health"},
    @{Name="Account Service"; Port=8082; Path="/actuator/health"},
    @{Name="Transaction Service"; Port=8083; Path="/actuator/health"},
    @{Name="Notification Service"; Port=8084; Path="/actuator/health"}
)

# Check each service
$results = @()
foreach ($service in $services) {
    $result = Test-ServiceHealth -Name $service.Name -Port $service.Port -Path $service.Path
    $results += $result
    
    $statusColor = if ($result.Status -eq "UP") { "Green" } else { "Red" }
    $statusIcon = if ($result.Status -eq "UP") { "✓" } else { "✗" }
    
    Write-Host "[$statusIcon] " -NoNewline -ForegroundColor $statusColor
    Write-Host "$($result.Name.PadRight(25))" -NoNewline
    Write-Host "Port: $($result.Port) " -NoNewline
    Write-Host "Status: " -NoNewline
    Write-Host "$($result.Status.PadRight(6))" -NoNewline -ForegroundColor $statusColor
    
    if ($result.Status -eq "UP") {
        Write-Host "($($result.ResponseTime)ms)" -ForegroundColor Gray
    } else {
        Write-Host ""
    }
}

# Summary
Write-Host ""
Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray

$upCount = ($results | Where-Object { $_.Status -eq "UP" }).Count
$downCount = ($results | Where-Object { $_.Status -eq "DOWN" }).Count
$totalCount = $results.Count

Write-Host "Summary: " -NoNewline
Write-Host "$upCount UP" -NoNewline -ForegroundColor Green
Write-Host " | " -NoNewline
Write-Host "$downCount DOWN" -NoNewline -ForegroundColor Red
Write-Host " | Total: $totalCount"

# Check Java processes
$javaProcesses = Get-Process java -ErrorAction SilentlyContinue
if ($javaProcesses) {
    Write-Host "Java Processes: $($javaProcesses.Count)" -ForegroundColor Yellow
} else {
    Write-Host "Java Processes: 0 (No services running!)" -ForegroundColor Red
}

Write-Host ""

# Recommendations
if ($downCount -gt 0) {
    Write-Host "⚠ Recommendations:" -ForegroundColor Yellow
    Write-Host ""
    
    $downServices = $results | Where-Object { $_.Status -eq "DOWN" }
    foreach ($service in $downServices) {
        Write-Host "  • Start $($service.Name):" -ForegroundColor Yellow
        
        $serviceDir = switch ($service.Name) {
            "Eureka Server" { "eureka-server" }
            "API Gateway" { "api-gateway" }
            "User Service" { "user-service" }
            "Account Service" { "account-service" }
            "Transaction Service" { "transaction-service" }
            "Notification Service" { "notification-service" }
        }
        
        Write-Host "    cd $serviceDir && mvn spring-boot:run" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
Write-Host "Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor DarkGray
```

**Usage:**
```powershell
# Basic check
.\check-all-services.ps1

# Detailed check
.\check-all-services.ps1 -Detailed
```

---

## 🎯 Quick Reference

### Visual Check (Easiest)
```
http://localhost:8761
→ Look at registered services
```

### Command Line Check (Fast)
```powershell
# Check ports
netstat -ano | findstr "8761 8080 8081 8082 8083 8084"

# Check Java processes
Get-Process java
```

### Automated Check (Best)
```powershell
.\check-all-services.ps1
```

---

## 🚨 Common Issues

### Issue 1: Service shows in Eureka but health check fails
**Cause**: Service is starting up or shutting down
**Solution**: Wait 30-60 seconds and check again

### Issue 2: No services in Eureka
**Cause**: Eureka Server is down
**Solution**: Start Eureka Server first

### Issue 3: Service won't start
**Cause**: Port already in use
**Check**: 
```powershell
netstat -ano | findstr :8081
```
**Solution**: Kill the process using that port

### Issue 4: Service starts but crashes
**Cause**: Memory issues, database connection, etc.
**Check**: Look at console logs for errors

---

## 📊 Expected Output (All Services UP)

### Eureka Dashboard
```
Instances currently registered with Eureka:
- API-GATEWAY (1 instance)
- USER-SERVICE (1 instance)
- ACCOUNT-SERVICE (1 instance)
- TRANSACTION-SERVICE (1 instance)
- NOTIFICATION-SERVICE (1 instance)
```

### Health Check Script
```
[✓] Eureka Server         Port: 8761  Status: UP     (234ms)
[✓] API Gateway           Port: 8080  Status: UP     (156ms)
[✓] User Service          Port: 8081  Status: UP     (123ms)
[✓] Account Service       Port: 8082  Status: UP     (145ms)
[✓] Transaction Service   Port: 8083  Status: UP     (167ms)
[✓] Notification Service  Port: 8084  Status: UP     (134ms)

Summary: 6 UP | 0 DOWN | Total: 6
```

---

## 🔧 Troubleshooting Commands

```powershell
# 1. Check if any Java process is running
Get-Process java -ErrorAction SilentlyContinue

# 2. Check specific port
Test-NetConnection -ComputerName localhost -Port 8761

# 3. Kill all Java processes (if needed)
Get-Process java | Stop-Process -Force

# 4. Check port usage
Get-NetTCPConnection -LocalPort 8761 -State Listen

# 5. Check Eureka registration
Invoke-WebRequest http://localhost:8761/eureka/apps -UseBasicParsing
```

---

**Recommendation**: Save the comprehensive health check script and run it whenever you need to check service status!
