# Production JVM Configuration Guide

## 🏭 Production vs Development Settings

### Current Development Settings (NOT for Production)
```
-Xms256m
-Xmx512m
-XX:MetaspaceSize=128m
-XX:MaxMetaspaceSize=256m
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
```

**Purpose**: Optimized for low-memory development machines (8 GB RAM with limited free memory)
**Suitable for**: Local development, testing, learning
**NOT suitable for**: Production, staging, or high-traffic environments

---

## ✅ Production-Ready JVM Settings

### Option 1: Standard Production (Recommended)

**For servers with 8+ GB RAM per service:**

```bash
# Heap Settings
-Xms2048m                           # Initial heap: 2 GB
-Xmx4096m                           # Maximum heap: 4 GB

# Metaspace Settings
-XX:MetaspaceSize=256m              # Initial metaspace: 256 MB
-XX:MaxMetaspaceSize=512m           # Maximum metaspace: 512 MB

# Garbage Collection (G1GC - Recommended for production)
-XX:+UseG1GC                        # Use G1 Garbage Collector
-XX:MaxGCPauseMillis=200            # Target max pause: 200ms
-XX:G1HeapRegionSize=16m            # G1 region size
-XX:InitiatingHeapOccupancyPercent=45  # Start GC at 45% heap usage

# Performance Tuning
-XX:+UseStringDeduplication         # Reduce memory for duplicate strings
-XX:+ParallelRefProcEnabled         # Parallel reference processing

# Monitoring & Diagnostics
-XX:+HeapDumpOnOutOfMemoryError     # Create heap dump on OOM
-XX:HeapDumpPath=/var/log/banking-system/heapdump.hprof
-XX:+PrintGCDetails                 # Print GC details
-XX:+PrintGCDateStamps              # Print GC timestamps
-Xloggc:/var/log/banking-system/gc.log  # GC log file

# JMX Monitoring (for production monitoring tools)
-Dcom.sun.management.jmxremote
-Dcom.sun.management.jmxremote.port=9010
-Dcom.sun.management.jmxremote.authenticate=false
-Dcom.sun.management.jmxremote.ssl=false
```

**Memory Requirements per Service**: 4-5 GB
**Total for 6 services**: 24-30 GB RAM

---

### Option 2: High-Traffic Production

**For servers with 16+ GB RAM per service:**

```bash
# Heap Settings
-Xms4096m                           # Initial heap: 4 GB
-Xmx8192m                           # Maximum heap: 8 GB

# Metaspace Settings
-XX:MetaspaceSize=512m              # Initial metaspace: 512 MB
-XX:MaxMetaspaceSize=1024m          # Maximum metaspace: 1 GB

# Garbage Collection
-XX:+UseG1GC
-XX:MaxGCPauseMillis=100            # Lower pause time for better responsiveness
-XX:G1HeapRegionSize=32m
-XX:InitiatingHeapOccupancyPercent=40
-XX:ConcGCThreads=4                 # Concurrent GC threads
-XX:ParallelGCThreads=8             # Parallel GC threads

# Performance Tuning
-XX:+UseStringDeduplication
-XX:+ParallelRefProcEnabled
-XX:+AlwaysPreTouch                 # Pre-touch memory pages at startup
-XX:+UseNUMA                        # NUMA-aware memory allocation

# Monitoring & Diagnostics
-XX:+HeapDumpOnOutOfMemoryError
-XX:HeapDumpPath=/var/log/banking-system/heapdump.hprof
-XX:+PrintGCDetails
-XX:+PrintGCDateStamps
-XX:+UseGCLogFileRotation           # Rotate GC logs
-XX:NumberOfGCLogFiles=10
-XX:GCLogFileSize=100M
-Xloggc:/var/log/banking-system/gc.log

# JMX Monitoring
-Dcom.sun.management.jmxremote
-Dcom.sun.management.jmxremote.port=9010
-Dcom.sun.management.jmxremote.authenticate=true
-Dcom.sun.management.jmxremote.ssl=true
```

**Memory Requirements per Service**: 8-10 GB
**Total for 6 services**: 48-60 GB RAM

---

### Option 3: Containerized Production (Docker/Kubernetes)

**For Docker containers with resource limits:**

```bash
# Heap Settings (70-80% of container memory)
-Xms1024m                           # Initial heap: 1 GB
-Xmx2048m                           # Maximum heap: 2 GB

# Container-aware settings (Java 8u191+, Java 11+)
-XX:+UseContainerSupport            # Enable container awareness
-XX:MaxRAMPercentage=75.0           # Use 75% of container memory
-XX:InitialRAMPercentage=50.0       # Initial 50% of container memory

# Metaspace
-XX:MetaspaceSize=256m
-XX:MaxMetaspaceSize=512m

# Garbage Collection
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:G1HeapRegionSize=16m

# Performance
-XX:+UseStringDeduplication
-XX:+ParallelRefProcEnabled

# Monitoring
-XX:+HeapDumpOnOutOfMemoryError
-XX:HeapDumpPath=/var/log/heapdump.hprof
-XX:+PrintGCDetails
-XX:+PrintGCDateStamps
-Xloggc:/var/log/gc.log
```

**Container Resource Limits** (per service):
```yaml
resources:
  requests:
    memory: "2Gi"
    cpu: "1000m"
  limits:
    memory: "3Gi"
    cpu: "2000m"
```

---

## 📊 Memory Sizing Guidelines

### Service-Specific Recommendations

| Service | Development | Production (Standard) | Production (High-Traffic) |
|---------|-------------|----------------------|---------------------------|
| **Eureka Server** | 512 MB | 2 GB | 4 GB |
| **API Gateway** | 512 MB | 4 GB | 8 GB |
| **User Service** | 512 MB | 3 GB | 6 GB |
| **Account Service** | 512 MB | 3 GB | 6 GB |
| **Transaction Service** | 512 MB | 4 GB | 8 GB |
| **Notification Service** | 512 MB | 2 GB | 4 GB |
| **Total** | ~3 GB | ~18 GB | ~36 GB |

---

## 🎯 How to Apply Production Settings

### Method 1: Update .mvn/jvm.config (Per Service)

**For Eureka Server:**
```bash
# Edit: eureka-server/.mvn/jvm.config
-Xms2048m
-Xmx4096m
-XX:MetaspaceSize=256m
-XX:MaxMetaspaceSize=512m
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:+HeapDumpOnOutOfMemoryError
-XX:HeapDumpPath=/var/log/banking-system/eureka-heapdump.hprof
```

**For API Gateway:**
```bash
# Edit: api-gateway/.mvn/jvm.config
-Xms4096m
-Xmx8192m
-XX:MetaspaceSize=512m
-XX:MaxMetaspaceSize=1024m
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:+HeapDumpOnOutOfMemoryError
-XX:HeapDumpPath=/var/log/banking-system/gateway-heapdump.hprof
```

### Method 2: Environment Variables (Recommended for Production)

**Create production startup script:**
```bash
#!/bin/bash
# start-production.sh

# Eureka Server
export EUREKA_JAVA_OPTS="-Xms2048m -Xmx4096m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m"

# API Gateway
export GATEWAY_JAVA_OPTS="-Xms4096m -Xmx8192m -XX:MetaspaceSize=512m -XX:MaxMetaspaceSize=1024m"

# User Service
export USER_SERVICE_JAVA_OPTS="-Xms3072m -Xmx6144m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m"

# Start services
java $EUREKA_JAVA_OPTS -jar eureka-server.jar &
java $GATEWAY_JAVA_OPTS -jar api-gateway.jar &
java $USER_SERVICE_JAVA_OPTS -jar user-service.jar &
```

### Method 3: Docker Compose (Containerized)

```yaml
version: '3.8'
services:
  eureka-server:
    image: banking-system/eureka-server:latest
    environment:
      - JAVA_OPTS=-Xms2048m -Xmx4096m -XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0
    deploy:
      resources:
        limits:
          memory: 5G
          cpus: '2'
        reservations:
          memory: 3G
          cpus: '1'
    ports:
      - "8761:8761"

  api-gateway:
    image: banking-system/api-gateway:latest
    environment:
      - JAVA_OPTS=-Xms4096m -Xmx8192m -XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0
    deploy:
      resources:
        limits:
          memory: 10G
          cpus: '4'
        reservations:
          memory: 6G
          cpus: '2'
    ports:
      - "8080:8080"
```

### Method 4: Kubernetes Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eureka-server
spec:
  replicas: 2
  template:
    spec:
      containers:
      - name: eureka-server
        image: banking-system/eureka-server:latest
        env:
        - name: JAVA_OPTS
          value: "-Xms2048m -Xmx4096m -XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
        resources:
          requests:
            memory: "3Gi"
            cpu: "1000m"
          limits:
            memory: "5Gi"
            cpu: "2000m"
        livenessProbe:
          httpGet:
            path: /actuator/health
            port: 8761
          initialDelaySeconds: 90
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /actuator/health
            port: 8761
          initialDelaySeconds: 60
          periodSeconds: 5
```

---

## 🔍 Production Monitoring

### Essential Metrics to Monitor

1. **Heap Usage**
   - Current heap usage
   - Max heap usage
   - Heap usage trend

2. **Garbage Collection**
   - GC frequency
   - GC pause times
   - GC throughput

3. **Metaspace**
   - Metaspace usage
   - Class loading/unloading

4. **Thread Count**
   - Active threads
   - Peak threads
   - Deadlocked threads

### Monitoring Tools

**Option 1: Prometheus + Grafana**
```yaml
# application.yml (add to all services)
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  metrics:
    export:
      prometheus:
        enabled: true
```

**Option 2: New Relic / DataDog / AppDynamics**
```bash
# Add APM agent
-javaagent:/path/to/newrelic.jar
-Dnewrelic.config.file=/path/to/newrelic.yml
```

**Option 3: ELK Stack (Elasticsearch, Logstash, Kibana)**
```bash
# Configure logging
-Dlogging.file=/var/log/banking-system/application.log
```

---

## ⚡ Performance Tuning Checklist

### Before Production Deployment

- [ ] **Load Testing**: Test with expected production traffic
- [ ] **Stress Testing**: Test with 2-3x expected traffic
- [ ] **Memory Profiling**: Identify memory leaks
- [ ] **GC Tuning**: Optimize GC for your workload
- [ ] **Connection Pooling**: Configure database connection pools
- [ ] **Thread Pools**: Configure appropriate thread pool sizes
- [ ] **Monitoring**: Set up APM and alerting
- [ ] **Logging**: Configure proper log levels and rotation
- [ ] **Health Checks**: Implement health check endpoints
- [ ] **Circuit Breakers**: Add resilience patterns

---

## 📋 Production Deployment Recommendations

### Infrastructure

1. **Separate Servers**: Deploy each service on separate servers/containers
2. **Load Balancing**: Use load balancers for horizontal scaling
3. **Auto-scaling**: Configure auto-scaling based on CPU/memory
4. **High Availability**: Run multiple instances of each service
5. **Database**: Use production-grade database with replication

### Configuration

1. **Externalized Config**: Use Spring Cloud Config Server
2. **Secrets Management**: Use Vault or AWS Secrets Manager
3. **Environment-specific**: Different configs for dev/staging/prod
4. **Feature Flags**: Use feature toggles for gradual rollouts

### Security

1. **HTTPS**: Enable SSL/TLS for all communications
2. **Authentication**: Implement OAuth2/JWT properly
3. **Rate Limiting**: Add rate limiting to prevent abuse
4. **Input Validation**: Validate all inputs
5. **Security Headers**: Add security headers to responses

---

## 🎯 Summary

| Aspect | Development (Current) | Production (Recommended) |
|--------|----------------------|--------------------------|
| **Heap Size** | 512 MB | 2-8 GB per service |
| **Metaspace** | 256 MB | 512 MB - 1 GB |
| **Total RAM** | 3-5 GB | 20-60 GB |
| **GC Strategy** | G1GC (basic) | G1GC (tuned) |
| **Monitoring** | None | APM + Metrics |
| **Logging** | Console | File + ELK Stack |
| **Deployment** | Single machine | Distributed/Containerized |
| **Scaling** | Manual | Auto-scaling |

---

## ✅ Action Items for Production

1. **Increase heap sizes** to 2-8 GB per service
2. **Add monitoring** (Prometheus, New Relic, etc.)
3. **Configure logging** with rotation
4. **Set up health checks** and readiness probes
5. **Implement circuit breakers** (Resilience4j)
6. **Add distributed tracing** (Sleuth + Zipkin)
7. **Configure connection pools** appropriately
8. **Set up auto-scaling** policies
9. **Implement proper security** (HTTPS, OAuth2)
10. **Load test** before going live

---

**Bottom Line**: Your current settings are **perfect for development** but need **significant increases** for production. Plan for at least **20-30 GB RAM** for a production deployment of all 6 services.
