# Memory Issue Resolution Guide

## Problem
Java Runtime Environment ran out of memory when trying to start Eureka Server.

**Error**: `Native memory allocation (malloc) failed to allocate 1048576 bytes for AllocateHeap`

## Root Cause
- System has only ~800 MB free RAM (out of 8 GB total)
- Multiple applications consuming memory
- JVM couldn't allocate minimum required heap space

## Solutions Applied

### 1. JVM Memory Configuration (`.mvn/jvm.config`)
Created a JVM configuration file with conservative memory settings:
- **Initial Heap (-Xms)**: 256 MB
- **Maximum Heap (-Xmx)**: 512 MB
- **Initial Metaspace**: 128 MB
- **Maximum Metaspace**: 256 MB
- **Garbage Collector**: G1GC for better memory management

This file is automatically picked up by Maven when running the application.

### 2. Maven Plugin Configuration (`pom.xml`)
Added JVM arguments to the Spring Boot Maven plugin as a backup configuration method.

## How to Run Eureka Server Now

### Option 1: Using Maven (Recommended)
```bash
cd F:\Interview-Preparation\online-banking-system\eureka-server
mvn spring-boot:run
```

### Option 2: Using JAR file
```bash
cd F:\Interview-Preparation\online-banking-system\eureka-server
mvn clean package
java -Xms256m -Xmx512m -XX:MetaspaceSize=128m -XX:MaxMetaspaceSize=256m -jar target/eureka-server-1.0.0.jar
```

### Option 3: From IDE (STS/Eclipse/IntelliJ)
Add these VM arguments in Run Configuration:
```
-Xms256m -Xmx512m -XX:MetaspaceSize=128m -XX:MaxMetaspaceSize=256m
```

## Additional Recommendations

### Immediate Actions
1. **Close unnecessary applications** to free up RAM
2. **Check Task Manager** for memory-hungry processes
3. **Restart your computer** if memory is critically low

### Long-term Solutions
1. **Upgrade RAM**: Consider upgrading from 8 GB to 16 GB for better development experience
2. **Use Lightweight IDE**: If using heavy IDEs, consider switching to VS Code for some tasks
3. **Monitor Memory**: Use Task Manager or Resource Monitor to track memory usage

### Memory Settings Explanation

| Setting | Value | Purpose |
|---------|-------|---------|
| `-Xms256m` | 256 MB | Initial heap size (starting memory) |
| `-Xmx512m` | 512 MB | Maximum heap size (prevents unlimited growth) |
| `-XX:MetaspaceSize=128m` | 128 MB | Initial metaspace (for class metadata) |
| `-XX:MaxMetaspaceSize=256m` | 256 MB | Maximum metaspace |
| `-XX:+UseG1GC` | - | Use G1 Garbage Collector (better for low memory) |
| `-XX:MaxGCPauseMillis=200` | 200 ms | Target max pause time for GC |

### Adjusting Memory Settings

If you still face issues:
- **Reduce further**: `-Xms128m -Xmx384m`
- **If you have more free RAM**: `-Xms512m -Xmx1024m`

### Monitoring Memory Usage

To check current memory usage:
```bash
# Windows PowerShell
Get-Process java | Select-Object ProcessName, @{Name="Memory(MB)";Expression={[math]::Round($_.WorkingSet64/1MB,2)}}
```

## Troubleshooting

### If the issue persists:
1. Check available RAM:
   ```powershell
   Get-CimInstance Win32_OperatingSystem | Select-Object FreePhysicalMemory, TotalVisibleMemorySize
   ```

2. Kill Java processes:
   ```powershell
   Get-Process java | Stop-Process -Force
   ```

3. Clear Maven cache (if corrupted):
   ```bash
   mvn clean
   ```

4. Restart your IDE

### Common Errors and Solutions

| Error | Solution |
|-------|----------|
| "Could not reserve enough space for object heap" | Reduce `-Xmx` value |
| "Metaspace" errors | Reduce `-XX:MaxMetaspaceSize` |
| "GC overhead limit exceeded" | Increase `-Xmx` or optimize code |
| Application crashes after startup | Increase `-Xmx` to 768m or 1024m |

## Verifying the Fix

After applying these changes:
1. Clean the project: `mvn clean`
2. Start Eureka Server: `mvn spring-boot:run`
3. Check console for successful startup
4. Access Eureka Dashboard: `http://localhost:8888`

## Notes
- Eureka Server is lightweight and should run fine with 512 MB heap
- If running multiple microservices, start them one at a time
- Monitor memory usage and adjust settings as needed
- The `.mvn/jvm.config` file applies to all Maven commands for this project
