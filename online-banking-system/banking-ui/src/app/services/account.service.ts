import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface Account {
    id: number;
    accountNumber: string;
    userId: number;
    accountType: string;
    balance: number;
    currency: string;
    status: string;
    createdAt: string;
}

@Injectable({
    providedIn: 'root'
})
export class AccountService {
    private apiUrl = 'http://localhost:8080/api/accounts';

    constructor(private http: HttpClient) { }

    createAccount(accountData: any): Observable<Account> {
        return this.http.post<Account>(`${this.apiUrl}/create`, accountData);
    }

    getAccountsByUserId(userId: number): Observable<Account[]> {
        return this.http.get<Account[]>(`${this.apiUrl}/user/${userId}`);
    }

    getAccountById(accountId: number): Observable<Account> {
        return this.http.get<Account>(`${this.apiUrl}/${accountId}`);
    }

    getAccountByNumber(accountNumber: string): Observable<Account> {
        return this.http.get<Account>(`${this.apiUrl}/number/${accountNumber}`);
    }

    getBalance(accountId: number): Observable<{ balance: number }> {
        return this.http.get<{ balance: number }>(`${this.apiUrl}/${accountId}/balance`);
    }
}
