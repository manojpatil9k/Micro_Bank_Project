import { Component, OnInit } from '@angular/core';
import { AuthService, User } from '../../services/auth.service';
import { AccountService, Account } from '../../services/account.service';
import { TransactionService, Transaction } from '../../services/transaction.service';

@Component({
    selector: 'app-dashboard',
    templateUrl: './dashboard.component.html',
    styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent implements OnInit {
    currentUser: User | null = null;
    accounts: Account[] = [];
    recentTransactions: Transaction[] = [];
    totalBalance = 0;
    loading = true;

    constructor(
        private authService: AuthService,
        private accountService: AccountService,
        private transactionService: TransactionService
    ) { }

    ngOnInit(): void {
        this.currentUser = this.authService.getCurrentUser();
        if (this.currentUser) {
            this.loadDashboardData();
        }
    }

    loadDashboardData(): void {
        if (!this.currentUser) return;

        this.accountService.getAccountsByUserId(this.currentUser.id).subscribe({
            next: (accounts) => {
                this.accounts = accounts;
                this.totalBalance = accounts.reduce((sum, acc) => sum + acc.balance, 0);
            },
            error: (error) => console.error('Error loading accounts:', error)
        });

        this.transactionService.getTransactionsByUser(this.currentUser.id).subscribe({
            next: (transactions) => {
                this.recentTransactions = transactions.slice(0, 5);
                this.loading = false;
            },
            error: (error) => {
                console.error('Error loading transactions:', error);
                this.loading = false;
            }
        });
    }
}
