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
    
    if ($Detailed) {
        Write-Host ""
        Write-Host "Java Process Details:" -ForegroundColor Yellow
        $javaProcesses | ForEach-Object {
            $memMB = [math]::Round($_.WorkingSet64/1MB, 2)
            Write-Host "  PID: $($_.Id) | Memory: $memMB MB | Started: $($_.StartTime)" -ForegroundColor Gray
        }
    }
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
    
    Write-Host ""
    Write-Host "  Or use the startup script:" -ForegroundColor Yellow
    Write-Host "    .\start-backend.bat" -ForegroundColor Gray
}

Write-Host ""
Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
Write-Host "Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Tip: Run with -Detailed flag for more information" -ForegroundColor DarkGray
