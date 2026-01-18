# Online Banking System

A full-stack microservices-based online banking application built with Spring Boot and Angular.

## 🏗️ Architecture

This system follows a microservices architecture with the following components:

### Backend Services
- **Eureka Server** (Port 8888) - Service Discovery
- **API Gateway** (Port 8080) - Entry point with JWT authentication
- **User Service** (Port 8081) - User management and authentication
- **Account Service** (Port 8082) - Bank account management
- **Transaction Service** (Port 8083) - Fund transfers and transaction history
- **Notification Service** (Port 8084) - Transaction notifications

### Frontend
- **Angular Application** (Port 4200) - Modern, responsive UI

## 🛠️ Technology Stack

### Backend
- **Java 8**
- **Spring Boot 2.7.18**
- **Spring Cloud 2021.0.8**
- **Spring Security** with JWT
- **Spring Data JPA**
- **MySQL 8.0**
- **Netflix Eureka** for service discovery
- **Spring Cloud Gateway** for API routing
- **OpenFeign** for inter-service communication

### Frontend
- **Angular 15**
- **TypeScript**
- **RxJS**
- **CSS3** with modern animations

## 📋 Prerequisites

Before running the application, ensure you have:

1. **Java Development Kit (JDK) 8** or higher
2. **Maven 3.6+**
3. **MySQL 8.0+**
4. **Node.js 16+** and npm
5. **Angular CLI 15**

## 🗄️ Database Setup

Create the following MySQL databases:

```sql
CREATE DATABASE user_db;
CREATE DATABASE account_db;
CREATE DATABASE transaction_db;
CREATE DATABASE notification_db;
```

Update database credentials in each service's `application.yml` file:
```yaml
spring:
  datasource:
    username: root
    password: root  # Change to your MySQL password
```

## 🚀 Running the Application

### Step 1: Start Backend Services

Start services in the following order:

#### 1. Eureka Server
```bash
cd eureka-server
mvn spring-boot:run
```
Access at: http://localhost:8888

#### 2. API Gateway
```bash
cd api-gateway
mvn spring-boot:run
```

#### 3. User Service
```bash
cd user-service
mvn spring-boot:run
```

#### 4. Account Service
```bash
cd account-service
mvn spring-boot:run
```

#### 5. Transaction Service
```bash
cd transaction-service
mvn spring-boot:run
```

#### 6. Notification Service
```bash
cd notification-service
mvn spring-boot:run
```

**Wait for all services to register with Eureka** (check http://localhost:8888)

### Step 2: Start Frontend

```bash
cd banking-ui
npm install
ng serve
```

Access the application at: **http://localhost:4200**

## 📱 Application Features

### User Management
- ✅ User registration with validation
- ✅ Secure login with JWT authentication
- ✅ Profile management

### Account Management
- ✅ Create multiple bank accounts (Savings, Checking, Fixed Deposit)
- ✅ View account details and balances
- ✅ Account status management

### Transactions
- ✅ Fund transfers between accounts
- ✅ Real-time balance updates
- ✅ Transaction history with status tracking
- ✅ Transaction validation and error handling

### Notifications
- ✅ Transaction notifications
- ✅ Read/Unread status management
- ✅ Notification center

### Security
- ✅ JWT-based authentication
- ✅ Secure API endpoints
- ✅ Password encryption with BCrypt
- ✅ Route guards in frontend

## 🎨 UI Features

- **Modern Design** - Gradient backgrounds, glassmorphism effects
- **Responsive Layout** - Works on desktop, tablet, and mobile
- **Smooth Animations** - Hover effects, transitions, and micro-interactions
- **Intuitive Navigation** - Easy-to-use interface with clear visual hierarchy
- **Real-time Updates** - Instant feedback on all operations

## 📊 API Endpoints

### Authentication (via API Gateway)
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login

### Accounts
- `POST /api/accounts/create` - Create account
- `GET /api/accounts/user/{userId}` - Get user accounts
- `GET /api/accounts/{accountId}` - Get account details
- `GET /api/accounts/{accountId}/balance` - Get balance

### Transactions
- `POST /api/transactions/transfer` - Transfer funds
- `GET /api/transactions/user/{userId}` - Get user transactions
- `GET /api/transactions/account/{accountNumber}` - Get account transactions

### Notifications
- `GET /api/notifications/user/{userId}` - Get notifications
- `PUT /api/notifications/{id}/read` - Mark as read
- `PUT /api/notifications/user/{userId}/read-all` - Mark all as read

## 🔐 Default Configuration

### JWT Settings
- **Secret Key**: `mySecretKey12345678901234567890123456789012`
- **Expiration**: 24 hours (86400000 ms)

⚠️ **Important**: Change the JWT secret in production!

### Database Credentials
- **Username**: `root`
- **Password**: `root`

Update these in each service's `application.yml` file.

## 📁 Project Structure

```
online-banking-system/
├── eureka-server/          # Service discovery
├── api-gateway/            # API Gateway with JWT filter
├── user-service/           # User management
├── account-service/        # Account management
├── transaction-service/    # Transaction processing
├── notification-service/   # Notifications
├── banking-ui/             # Angular frontend
└── pom.xml                 # Parent POM
```

## 🧪 Testing the Application

### 1. Register a User
- Navigate to http://localhost:4200
- Click "Register here"
- Fill in the registration form
- Submit and login

### 2. Create an Account
- After login, go to "Accounts"
- Click "+ New Account"
- Select account type and initial deposit
- Submit to create

### 3. Transfer Funds
- Go to "Transfer"
- Select source account
- Enter destination account number
- Enter amount and description
- Submit transfer

### 4. View History
- Check "Transactions" for transaction history
- View "Notifications" for transaction alerts

## 🐛 Troubleshooting

### Services not registering with Eureka
- Ensure Eureka Server is running first
- Check firewall settings
- Verify `eureka.client.service-url.defaultZone` in application.yml

### Database connection errors
- Verify MySQL is running
- Check database credentials
- Ensure databases are created

### Frontend can't connect to backend
- Verify all backend services are running
- Check API Gateway is running on port 8080
- Check browser console for CORS errors

### JWT authentication issues
- Ensure JWT secret matches in API Gateway and User Service
- Check token expiration time
- Verify Authorization header format: `Bearer <token>`

## 🔄 Service Communication Flow

```
Angular App → API Gateway → Microservices
                ↓
            JWT Filter
                ↓
          Eureka Discovery
                ↓
        Route to Service
```

## 📈 Future Enhancements

- [ ] Add Spring Cloud Config Server
- [ ] Implement Circuit Breaker with Resilience4j
- [ ] Add distributed tracing with Sleuth and Zipkin
- [ ] Implement message queue with RabbitMQ/Kafka
- [ ] Add comprehensive unit and integration tests
- [ ] Implement Docker containerization
- [ ] Add Kubernetes deployment configurations
- [ ] Implement real email/SMS notifications
- [ ] Add transaction reports and analytics
- [ ] Implement loan and credit card services

## 📝 License

This project is created for educational purposes.

## 👨‍💻 Author

Built as a demonstration of microservices architecture with Spring Boot and Angular.

---

**Happy Banking! 🏦💰**
