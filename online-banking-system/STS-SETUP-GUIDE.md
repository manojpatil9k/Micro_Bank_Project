# Spring Tool Suite (STS) Setup Guide for Online Banking System

## Problem: SSL Certificate Error Preventing Dependency Download

The error you're seeing is due to SSL certificate validation issues when Maven tries to download dependencies from Maven Central.

## Solution: Configure STS to Use Custom Maven Settings

### Step 1: Configure Maven in STS

1. **Open STS**

2. **Go to Preferences:**
   - Windows/Linux: `Window` → `Preferences`
   - Mac: `STS` → `Preferences`

3. **Navigate to Maven Settings:**
   - Expand `Maven`
   - Click on `User Settings`

4. **Set Custom Settings File:**
   - Click `Browse` next to "User Settings"
   - Navigate to: `F:\Interview-Preparation\online-banking-system\settings.xml`
   - Click `Open`
   - Click `Update Settings` button
   - Click `Apply and Close`

### Step 2: Clear Maven Cache in STS

1. **Open Maven Repositories View:**
   - `Window` → `Show View` → `Other`
   - Type "Maven Repositories"
   - Select it and click `Open`

2. **Rebuild Index:**
   - In the Maven Repositories view
   - Right-click on `Local Repositories` → `Rebuild Index`
   - Right-click on `Global Repositories` → `central` → `Rebuild Index`

### Step 3: Import the Project

1. **Import Maven Project:**
   - `File` → `Import`
   - Expand `Maven`
   - Select `Existing Maven Projects`
   - Click `Next`

2. **Select Root Directory:**
   - Click `Browse`
   - Navigate to: `F:\Interview-Preparation\online-banking-system`
   - Click `Select Folder`

3. **Select All Projects:**
   - You should see all 6 projects listed:
     - ✓ online-banking-system (parent)
     - ✓ eureka-server
     - ✓ api-gateway
     - ✓ user-service
     - ✓ account-service
     - ✓ transaction-service
     - ✓ notification-service
   - Make sure all are checked
   - Click `Finish`

### Step 4: Force Update Dependencies

1. **Update All Projects:**
   - In Project Explorer, select all projects (Ctrl+A)
   - Right-click → `Maven` → `Update Project`
   - Check `Force Update of Snapshots/Releases`
   - Click `OK`

### Step 5: Alternative - Configure Maven Settings Globally

If the above doesn't work, configure Maven globally:

1. **Copy settings.xml to Maven directory:**
   - Copy `F:\Interview-Preparation\online-banking-system\settings.xml`
   - To: `C:\Users\{YourUsername}\.m2\settings.xml`

2. **Restart STS**

3. **Re-import the project**

### Step 6: If Still Failing - Disable SSL Verification

1. **Open STS.ini file:**
   - Navigate to STS installation folder
   - Find `SpringToolSuite4.ini` or `STS.ini`

2. **Add these lines before `-vmargs`:**
   ```
   -Dmaven.wagon.http.ssl.insecure=true
   -Dmaven.wagon.http.ssl.allowall=true
   -Dmaven.wagon.http.ssl.ignore.validity.dates=true
   ```

3. **Restart STS**

### Step 7: Running the Services in STS

Once dependencies are downloaded:

1. **Start Eureka Server:**
   - Navigate to: `eureka-server/src/main/java/com/banking/eureka`
   - Right-click `EurekaServerApplication.java`
   - Select `Run As` → `Spring Boot App`
   - Wait for it to start (check console for "Started EurekaServerApplication")
   - Verify at: http://localhost:8888

2. **Start API Gateway:**
   - Navigate to: `api-gateway/src/main/java/com/banking/gateway`
   - Right-click `ApiGatewayApplication.java`
   - Select `Run As` → `Spring Boot App`

3. **Start Microservices (in any order):**
   - User Service: `user-service/.../UserServiceApplication.java`
   - Account Service: `account-service/.../AccountServiceApplication.java`
   - Transaction Service: `transaction-service/.../TransactionServiceApplication.java`
   - Notification Service: `notification-service/.../NotificationServiceApplication.java`

### Troubleshooting

**If dependencies still won't download:**

1. **Check Internet Connection**

2. **Check Proxy Settings (if behind corporate firewall):**
   - In `settings.xml`, add:
   ```xml
   <proxies>
     <proxy>
       <id>corporate-proxy</id>
       <active>true</active>
       <protocol>http</protocol>
       <host>your-proxy-host</host>
       <port>proxy-port</port>
     </proxy>
   </proxies>
   ```

3. **Use Different Repository Mirror:**
   - Edit `settings.xml`
   - Try these alternative mirrors:
     - Aliyun (China): http://maven.aliyun.com/nexus/content/groups/public/
     - UK Mirror: http://uk.maven.org/maven2
     - JBoss: https://repository.jboss.org/nexus/content/groups/public/

4. **Update Java:**
   - Download latest JDK 8 from: https://adoptium.net/
   - Update STS to use new JDK:
     - `Window` → `Preferences` → `Java` → `Installed JREs`
     - Add new JDK
     - Set as default

### Quick Commands for STS Console

If you prefer using embedded Maven:

```bash
# Right-click on project → Run As → Maven build...
# In Goals field, enter:

# To clean and install:
clean install -DskipTests -s ../settings.xml

# To just download dependencies:
dependency:resolve -s ../settings.xml

# To run a service:
spring-boot:run -s ../settings.xml
```

---

## Expected Console Output When Services Start

**Eureka Server:**
```
Started EurekaServerApplication in X seconds
Tomcat started on port(s): 8888
```

**Other Services:**
```
DiscoveryClient_SERVICE-NAME registered with Eureka
Started [ServiceName]Application in X seconds
Tomcat started on port(s): 808X
```

---

## Next Steps After All Services Are Running

1. **Verify in Eureka Dashboard:**
   - Open: http://localhost:8888
   - You should see all 5 services registered

2. **Start Angular Frontend:**
   - Open new terminal
   - `cd F:\Interview-Preparation\online-banking-system\banking-ui`
   - `npm install`
   - `ng serve`
   - Access: http://localhost:4200

---

Need help with any specific step? Let me know!
