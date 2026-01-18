import { Component, OnInit } from '@angular/core';
import { FormBuilder, FormGroup, Validators } from '@angular/forms';
import { AuthService } from '../../services/auth.service';
import { AccountService, Account } from '../../services/account.service';

@Component({
    selector: 'app-account-list',
    templateUrl: './account-list.component.html',
    styleUrls: ['./account-list.component.css']
})
export class AccountListComponent implements OnInit {
    accounts: Account[] = [];
    showCreateForm = false;
    createAccountForm: FormGroup;
    loading = false;
    errorMessage = '';

    constructor(
        private fb: FormBuilder,
        private authService: AuthService,
        private accountService: AccountService
    ) {
        this.createAccountForm = this.fb.group({
            accountType: ['SAVINGS', Validators.required],
            initialDeposit: [0, [Validators.required, Validators.min(0)]]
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
                    this.accounts = accounts;
                },
                error: (error) => console.error('Error loading accounts:', error)
            });
        }
    }

    toggleCreateForm(): void {
        this.showCreateForm = !this.showCreateForm;
        this.errorMessage = '';
    }

    createAccount(): void {
        if (this.createAccountForm.valid) {
            const user = this.authService.getCurrentUser();
            if (!user) return;

            this.loading = true;
            this.errorMessage = '';

            const accountData = {
                userId: user.id,
                ...this.createAccountForm.value
            };

            this.accountService.createAccount(accountData).subscribe({
                next: () => {
                    this.loadAccounts();
                    this.showCreateForm = false;
                    this.createAccountForm.reset({ accountType: 'SAVINGS', initialDeposit: 0 });
                    this.loading = false;
                },
                error: (error) => {
                    this.errorMessage = error.error?.error || 'Failed to create account';
                    this.loading = false;
                }
            });
        }
    }
}
