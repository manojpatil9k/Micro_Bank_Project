# Automatic Notifications Feature - Implementation Guide

## 📬 What Was Added

Automatic notifications are now sent to BOTH users (sender and receiver) whenever a fund transfer is completed.

---

## 🔧 Changes Made

### 1. Created Notification Service Client
**File:** `transaction-service/src/main/java/com/banking/transaction/client/NotificationServiceClient.java`

- Feign client to communicate with Notification Service
- Sends notification requests automatically

### 2. Created Notification Request DTO
**File:** `transaction-service/src/main/java/com/banking/transaction/dto/NotificationRequest.java`

- Data transfer object for notification data
- Contains: userId, type, subject, message, transactionId

### 3. Updated Transaction Service
**File:** `transaction-service/src/main/java/com/banking/transaction/service/TransactionService.java`

**Changes:**
- Added `NotificationServiceClient` dependency
- Added `sendTransactionNotifications()` method
- Integrated notification sending after successful transfers

---

## 📨 When Notifications Are Sent

Notifications are automatically created when:

### ✅ **Successful Fund Transfer**
After a transfer is completed, TWO notifications are sent:

1. **Sender Notification:**
   - Subject: "Money Sent"
   - Message: "You have successfully sent $X.XX to account XXXXXXXXXX. Transaction ID: TXNXXXXXXXXXX"

2. **Receiver Notification:**
   - Subject: "Money Received"
   - Message: "You have received $X.XX from account XXXXXXXXXX. Transaction ID: TXNXXXXXXXXXX"

---

## 🔄 How to Test

### Step 1: Restart Transaction Service

**In STS:**
1. Stop Transaction Service (red square button)
2. Right-click `TransactionServiceApplication.java`
3. Run As → Spring Boot App
4. Wait for "Started TransactionServiceApplication"

### Step 2: Perform a Transfer

**Option A: Using Angular Frontend**
1. Login to http://localhost:4200
2. Go to "Transfer" page
3. Select source account
4. Enter destination account number
5. Enter amount and submit

**Option B: Using Postman**
```
POST http://localhost:8080/api/transactions/transfer
Authorization: Bearer YOUR_JWT_TOKEN

Body:
{
  "fromAccountNumber": "123456789012",
  "toAccountNumber": "987654321098",
  "amount": 100.00,
  "description": "Test transfer"
}
```

### Step 3: Check Notifications

**Using Angular:**
1. Go to "Notifications" page
2. You should see 2 new notifications (one for sender, one for receiver)

**Using Postman:**
```
GET http://localhost:8080/api/notifications/user/1
Authorization: Bearer YOUR_JWT_TOKEN
```

---

## 📊 Notification Flow

```
User initiates transfer
        ↓
Transaction Service receives request
        ↓
Validates accounts
        ↓
Debits from source account
        ↓
Credits to destination account
        ↓
Marks transaction as COMPLETED
        ↓
Calls sendTransactionNotifications()
        ↓
Creates notification for SENDER
        ↓
Creates notification for RECEIVER
        ↓
Both notifications saved in database
        ↓
Users can view in Notifications page
```

---

## 🎯 Notification Details

### Sender Notification:
```json
{
  "userId": 1,
  "type": "EMAIL",
  "subject": "Money Sent",
  "message": "You have successfully sent $100.00 to account 987654321098. Transaction ID: TXNABC123DEF456",
  "status": "UNREAD",
  "transactionId": "TXNABC123DEF456"
}
```

### Receiver Notification:
```json
{
  "userId": 2,
  "type": "EMAIL",
  "subject": "Money Received",
  "message": "You have received $100.00 from account 123456789012. Transaction ID: TXNABC123DEF456",
  "status": "UNREAD",
  "transactionId": "TXNABC123DEF456"
}
```

---

## 🔍 Verification Steps

### 1. Check Transaction Service Console
After a transfer, you should see:
```
Transaction completed successfully
Sending notifications...
```

If notification fails (non-critical):
```
Failed to send notification: [error message]
```

### 2. Check Notification Service Console
You should see:
```
Simulating EMAIL notification to user 1: Money Sent
Simulating EMAIL notification to user 2: Money Received
```

### 3. Check Database
```sql
USE notification_db;
SELECT * FROM notifications ORDER BY created_at DESC LIMIT 10;
```

You should see 2 new notifications with:
- Different user_ids
- Same transaction_id
- Different subjects ("Money Sent" vs "Money Received")
- Status: "UNREAD"

---

## 🎨 Frontend Display

In the Angular Notifications page, users will see:

**For Sender:**
```
📧 Money Sent
You have successfully sent $100.00 to account 987654321098.
Transaction ID: TXNABC123DEF456
Just now
```

**For Receiver:**
```
📧 Money Received
You have received $100.00 from account 123456789012.
Transaction ID: TXNABC123DEF456
Just now
```

---

## ⚙️ Configuration

### Notification Types
Currently set to "EMAIL", but can be changed to:
- "SMS"
- "IN_APP"
- "PUSH"

### Error Handling
- Notification failures do NOT fail the transaction
- Errors are logged but transaction still completes
- This ensures money transfers aren't blocked by notification issues

---

## 🚀 Future Enhancements

### 1. Real Email Integration
Replace simulation with actual email sending:
- Use JavaMailSender
- Configure SMTP settings
- Send real emails

### 2. SMS Integration
- Integrate with Twilio or similar service
- Send SMS notifications

### 3. Push Notifications
- Implement WebSocket for real-time notifications
- Show toast/popup in Angular app

### 4. Notification Preferences
- Allow users to choose notification types
- Enable/disable specific notification categories

### 5. Notification Templates
- Create customizable templates
- Support multiple languages

---

## 📝 Summary

✅ **What Works Now:**
- Automatic notifications on every transfer
- Both sender and receiver get notified
- Notifications stored in database
- Visible in Angular frontend
- Accessible via API

✅ **What's Simulated:**
- Email/SMS sending (console output only)
- Actual delivery to email/phone

✅ **What's Next:**
- Restart Transaction Service
- Test with a transfer
- Check notifications page
- Verify both users receive notifications

---

**Notifications are now AUTOMATIC! Every transfer creates 2 notifications.** 🎉
