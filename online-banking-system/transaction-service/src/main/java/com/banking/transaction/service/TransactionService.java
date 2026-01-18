package com.banking.transaction.service;

import com.banking.transaction.client.AccountServiceClient;
import com.banking.transaction.client.NotificationServiceClient;
import com.banking.transaction.dto.AccountDTO;
import com.banking.transaction.dto.BalanceUpdateRequest;
import com.banking.transaction.dto.NotificationRequest;
import com.banking.transaction.dto.TransactionDTO;
import com.banking.transaction.dto.TransferRequest;
import com.banking.transaction.entity.Transaction;
import com.banking.transaction.repository.TransactionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class TransactionService {

    @Autowired
    private TransactionRepository transactionRepository;

    @Autowired
    private AccountServiceClient accountServiceClient;

    @Autowired
    private NotificationServiceClient notificationServiceClient;

    @Transactional
    public TransactionDTO transferFunds(TransferRequest request) {
        // Validate accounts exist
        AccountDTO fromAccount = accountServiceClient.getAccountByNumber(request.getFromAccountNumber());
        AccountDTO toAccount = accountServiceClient.getAccountByNumber(request.getToAccountNumber());

        if (fromAccount == null || toAccount == null) {
            throw new RuntimeException("Invalid account number");
        }

        if (!"ACTIVE".equals(fromAccount.getStatus())) {
            throw new RuntimeException("Source account is not active");
        }

        if (!"ACTIVE".equals(toAccount.getStatus())) {
            throw new RuntimeException("Destination account is not active");
        }

        // Create transaction record
        Transaction transaction = new Transaction();
        transaction.setTransactionId(generateTransactionId());
        transaction.setFromAccountNumber(request.getFromAccountNumber());
        transaction.setToAccountNumber(request.getToAccountNumber());
        transaction.setAmount(request.getAmount());
        transaction.setTransactionType("TRANSFER");
        transaction.setDescription(request.getDescription());
        transaction.setStatus("PENDING");

        Transaction savedTransaction = transactionRepository.save(transaction);

        try {
            // Debit from source account
            BalanceUpdateRequest debitRequest = new BalanceUpdateRequest(
                    request.getFromAccountNumber(),
                    request.getAmount(),
                    "DEBIT");
            accountServiceClient.updateBalance(debitRequest);

            // Credit to destination account
            BalanceUpdateRequest creditRequest = new BalanceUpdateRequest(
                    request.getToAccountNumber(),
                    request.getAmount(),
                    "CREDIT");
            accountServiceClient.updateBalance(creditRequest);

            // Update transaction status
            savedTransaction.setStatus("COMPLETED");
            transactionRepository.save(savedTransaction);

            // Send notifications to both users
            sendTransactionNotifications(fromAccount, toAccount, savedTransaction);

        } catch (Exception e) {
            savedTransaction.setStatus("FAILED");
            transactionRepository.save(savedTransaction);
            throw new RuntimeException("Transaction failed: " + e.getMessage());
        }

        return convertToDTO(savedTransaction);
    }

    public List<TransactionDTO> getTransactionsByAccountNumber(String accountNumber) {
        return transactionRepository.findByAccountNumber(accountNumber)
                .stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    public List<TransactionDTO> getTransactionsByUserId(Long userId) {
        List<AccountDTO> accounts = accountServiceClient.getAccountsByUserId(userId);

        return accounts.stream()
                .flatMap(account -> transactionRepository.findByAccountNumber(account.getAccountNumber()).stream())
                .map(this::convertToDTO)
                .distinct()
                .collect(Collectors.toList());
    }

    public TransactionDTO getTransactionById(Long transactionId) {
        Transaction transaction = transactionRepository.findById(transactionId)
                .orElseThrow(() -> new RuntimeException("Transaction not found"));
        return convertToDTO(transaction);
    }

    public TransactionDTO getTransactionByTransactionId(String transactionId) {
        Transaction transaction = transactionRepository.findByTransactionId(transactionId)
                .orElseThrow(() -> new RuntimeException("Transaction not found"));
        return convertToDTO(transaction);
    }

    private String generateTransactionId() {
        return "TXN" + UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase();
    }

    private TransactionDTO convertToDTO(Transaction transaction) {
        TransactionDTO dto = new TransactionDTO();
        dto.setId(transaction.getId());
        dto.setTransactionId(transaction.getTransactionId());
        dto.setFromAccountNumber(transaction.getFromAccountNumber());
        dto.setToAccountNumber(transaction.getToAccountNumber());
        dto.setAmount(transaction.getAmount());
        dto.setTransactionType(transaction.getTransactionType());
        dto.setStatus(transaction.getStatus());
        dto.setDescription(transaction.getDescription());
        dto.setCreatedAt(transaction.getCreatedAt());
        return dto;
    }

    private void sendTransactionNotifications(AccountDTO fromAccount, AccountDTO toAccount, Transaction transaction) {
        try {
            // Notification to sender
            NotificationRequest senderNotification = new NotificationRequest(
                    fromAccount.getUserId(),
                    "EMAIL",
                    "Money Sent",
                    String.format("You have successfully sent $%.2f to account %s. Transaction ID: %s",
                            transaction.getAmount(),
                            transaction.getToAccountNumber(),
                            transaction.getTransactionId()),
                    transaction.getTransactionId());
            notificationServiceClient.sendNotification(senderNotification);

            // Notification to receiver
            NotificationRequest receiverNotification = new NotificationRequest(
                    toAccount.getUserId(),
                    "EMAIL",
                    "Money Received",
                    String.format("You have received $%.2f from account %s. Transaction ID: %s",
                            transaction.getAmount(),
                            transaction.getFromAccountNumber(),
                            transaction.getTransactionId()),
                    transaction.getTransactionId());
            notificationServiceClient.sendNotification(receiverNotification);

        } catch (Exception e) {
            // Log error but don't fail the transaction
            System.err.println("Failed to send notification: " + e.getMessage());
        }
    }
}
