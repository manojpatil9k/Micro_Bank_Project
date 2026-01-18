import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { AuthService } from '../../services/auth.service';
import { AccountService, Account } from '../../services/account.service';
import { TransactionService } from '../../services/transaction.service';

@Component({
    selector: 'app-fund-transfer',
    templateUrl: './fund-transfer.component.html',
    styleUrls: ['./fund-transfer.component.css']
})
export class FundTransferComponent implements OnInit {
    transferForm: FormGroup;
    accounts: Account[] = [];
    loading = false;
    errorMessage = '';
    successMessage = '';

    constructor(
        private fb: FormBuilder,
        private authService: AuthService,
        private accountService: AccountService,
        private transactionService: TransactionService
    ) {
        this.transferForm = this.fb.group({
            fromAccountNumber: ['', Validators.required],
            toAccountNumber: ['', Validators.required],
            amount: [0, [Validators.required, Validators.min(0.01)]],
            description: ['']
        });
    }

    ngOnInit(): void {
        this.loadAccounts();
    }

    loadAccounts(): void {
        const user = this.authService.getCurrentUser();
        if (user) {
            this.accountService.getAccountsByUserId(user.id).subscribe({
                next: (accounts) => {
                    this.accounts = accounts.filter(acc => acc.status === 'ACTIVE');
                },
                error: (error) => console.error('Error loading accounts:', error)
            });
        }
    }

    onSubmit(): void {
        if (this.transferForm.valid) {
            this.loading = true;
            this.errorMessage = '';
            this.successMessage = '';

            this.transactionService.transferFunds(this.transferForm.value).subscribe({
                next: (transaction) => {
                    this.successMessage = `Transfer successful! Transaction ID: ${transaction.transactionId}`;
                    this.transferForm.reset();
                    this.loading = false;
                    this.loadAccounts();
                },
                error: (error) => {
                    this.errorMessage = error.error?.error || 'Transfer failed. Please try again.';
                    this.loading = false;
                }
            });
        }
    }
}
