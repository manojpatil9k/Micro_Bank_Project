import { Component, OnInit } from '@angular/core';
import { AuthService } from '../../services/auth.service';
import { TransactionService, Transaction } from '../../services/transaction.service';
import { AccountService } from '../../services/account.service';

@Component({
    selector: 'app-transaction-history',
    templateUrl: './transaction-history.component.html',
    styleUrls: ['./transaction-history.component.css']
})
export class TransactionHistoryComponent implements OnInit {
    transactions: Transaction[] = [];
    loading = true;
    userAccountNumbers: string[] = [];

    constructor(
        private authService: AuthService,
        private transactionService: TransactionService,
        private accountService: AccountService
    ) { }

    ngOnInit(): void {
        this.loadUserAccounts();
        this.loadTransactions();
    }

    loadUserAccounts(): void {
        const user = this.authService.getCurrentUser();
        if (user) {
            this.accountService.getAccountsByUserId(user.id).subscribe({
                next: (accounts) => {
                    this.userAccountNumbers = accounts.map(acc => acc.accountNumber);
                },
                error: (error) => console.error('Error loading accounts:', error)
            });
        }
    }

    loadTransactions(): void {
        const user = this.authService.getCurrentUser();
        if (user) {
            this.transactionService.getTransactionsByUser(user.id).subscribe({
                next: (transactions) => {
                    this.transactions = transactions;
                    this.loading = false;
                },
                error: (error) => {
                    console.error('Error loading transactions:', error);
                    this.loading = false;
                }
            });
        }
    }

    getTransactionClass(transaction: Transaction): string {
        return transaction.status === 'COMPLETED' ? 'completed' :
            transaction.status === 'FAILED' ? 'failed' : 'pending';
    }

    isDebit(transaction: Transaction): boolean {
        // If the from account is one of user's accounts, it's a debit
        return this.userAccountNumbers.includes(transaction.fromAccountNumber);
    }

    isCredit(transaction: Transaction): boolean {
        // If the to account is one of user's accounts, it's a credit
        return this.userAccountNumbers.includes(transaction.toAccountNumber);
    }

    getAmountClass(transaction: Transaction): string {
        if (this.isDebit(transaction)) {
            return 'amount-debit';
        } else if (this.isCredit(transaction)) {
            return 'amount-credit';
        }
        return '';
    }

    getTransactionSign(transaction: Transaction): string {
        if (this.isDebit(transaction)) {
            return '-';
        } else if (this.isCredit(transaction)) {
            return '+';
        }
        return '';
    }
}
