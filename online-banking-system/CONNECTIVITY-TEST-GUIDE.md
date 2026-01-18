# Frontend-Backend Connectivity Test Guide

## ✅ Backend Status (Working via Postman)

All backend services are running and accessible:
- ✅ Eureka Server: http://localhost:8888
- ✅ API Gateway: http://localhost:8080
- ✅ User Service: http://localhost:8081
- ✅ Account Service: http://localhost:8082
- ✅ Transaction Service: http://localhost:8083
- ✅ Notification Service: http://localhost:8084

## 🔧 CORS Fix Applied

Added CORS configuration to API Gateway to allow Angular frontend (localhost:4200) to connect.

**File Created:** `api-gateway/src/main/java/com/banking/gateway/config/CorsConfig.java`

## 🔄 Steps to Test Frontend Connectivity

### 1. Restart API Gateway

**In STS:**
1. Stop API Gateway (click red square in console)
2. Right-click `ApiGatewayApplication.java`
3. Select **Run As** → **Spring Boot App**
4. Wait for: `Started ApiGatewayApplication`

### 2. Start Angular Frontend

**In Terminal:**
```bash
cd f:\Interview-Preparation\online-banking-system\banking-ui
ng serve
```

Wait for:
```
✔ Compiled successfully.
** Angular Live Development Server is listening on localhost:4200 **
```

### 3. Test in Browser

1. **Open:** http://localhost:4200
2. **Open Browser DevTools:** Press F12
3. **Go to Console tab** - check for errors
4. **Go to Network tab** - monitor API calls

### 4. Test Registration

1. Click "Register here"
2. Fill in the form:
   - Full Name: Test User
   - Username: testuser
   - Email: test@example.com
   - Password: test123
3. Click "Register"
4. **Check Network tab** for the POST request to `/api/auth/register`
5. **Check Console** for any errors

### 5. Test Login

1. Enter credentials:
   - Username: testuser
   - Password: test123
2. Click "Login"
3. **Check Network tab** for the POST request to `/api/auth/login`
4. Should redirect to dashboard on success

## 🔍 Troubleshooting

### If you see CORS errors in browser console:

**Error:**
```
Access to XMLHttpRequest at 'http://localhost:8080/api/auth/login' from origin 'http://localhost:4200' 
has been blocked by CORS policy
```

**Solution:**
- Make sure API Gateway is restarted after adding CorsConfig.java
- Verify the CORS configuration allows localhost:4200

### If you see "Connection Refused":

**Check:**
1. API Gateway is running on port 8080
2. User Service is running on port 8081
3. All services are registered in Eureka (http://localhost:8888)

### If login returns 401 Unauthorized:

**Check:**
1. User was created successfully (check Postman)
2. Using correct username/password
3. Check User Service console for error logs

### If you see network timeout:

**Check:**
1. Backend services are running
2. No firewall blocking localhost connections
3. Check browser console for exact error

## 📊 Expected Network Requests

When you register/login, you should see in Network tab:

**Register:**
```
POST http://localhost:8080/api/auth/register
Status: 201 Created
Response: User object with id, username, email, etc.
```

**Login:**
```
POST http://localhost:8080/api/auth/login
Status: 200 OK
Response: { token: "...", type: "Bearer", user: {...} }
```

## ✅ Success Indicators

**Backend:**
- All 6 services showing in Eureka dashboard
- No errors in service consoles
- Postman tests working

**Frontend:**
- Angular compiles without errors
- No CORS errors in browser console
- Network requests return 200/201 status
- JWT token stored in localStorage
- Redirect to dashboard after login

## 🎯 Quick Test Checklist

- [ ] API Gateway restarted with CORS config
- [ ] All backend services running
- [ ] Angular frontend started (ng serve)
- [ ] Browser opened to http://localhost:4200
- [ ] DevTools open (F12)
- [ ] Registration successful
- [ ] Login successful
- [ ] Dashboard loads

---

**Current Status:** CORS configuration added. Restart API Gateway to apply changes.
