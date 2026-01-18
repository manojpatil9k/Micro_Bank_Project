import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface Transaction {
    id: number;
    transactionId: string;
    fromAccountNumber: string;
    toAccountNumber: string;
    amount: number;
    transactionType: string;
    status: string;
    description?: string;
    createdAt: string;
}

@Injectable({
    providedIn: 'root'
})
export class TransactionService {
    private apiUrl = 'http://localhost:8080/api/transactions';

    constructor(private http: HttpClient) { }

    transferFunds(transferData: any): Observable<Transaction> {
        return this.http.post<Transaction>(`${this.apiUrl}/transfer`, transferData);
    }

    getTransactionsByAccount(accountNumber: string): Observable<Transaction[]> {
        return this.http.get<Transaction[]>(`${this.apiUrl}/account/${accountNumber}`);
    }

    getTransactionsByUser(userId: number): Observable<Transaction[]> {
        return this.http.get<Transaction[]>(`${this.apiUrl}/user/${userId}`);
    }

    getTransactionById(transactionId: number): Observable<Transaction> {
        return this.http.get<Transaction>(`${this.apiUrl}/${transactionId}`);
    }
}
