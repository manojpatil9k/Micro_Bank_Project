package com.banking.transaction.dto;

public class NotificationRequest {
    private Long userId;
    private String type;
    private String subject;
    private String message;
    private String transactionId;

    public NotificationRequest() {
    }

    public NotificationRequest(Long userId, String type, String subject, String message, String transactionId) {
        this.userId = userId;
        this.type = type;
        this.subject = subject;
        this.message = message;
        this.transactionId = transactionId;
    }

    // Getters and Setters
    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getSubject() {
        return subject;
    }

    public void setSubject(String subject) {
        this.subject = subject;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getTransactionId() {
        return transactionId;
    }

    public void setTransactionId(String transactionId) {
        this.transactionId = transactionId;
    }
}
