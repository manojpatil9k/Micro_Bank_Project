import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface Notification {
    id: number;
    userId: number;
    type: string;
    subject: string;
    message: string;
    status: string;
    transactionId?: string;
    createdAt: string;
}

@Injectable({
    providedIn: 'root'
})
export class NotificationService {
    private apiUrl = 'http://localhost:8080/api/notifications';

    constructor(private http: HttpClient) { }

    getNotifications(userId: number): Observable<Notification[]> {
        return this.http.get<Notification[]>(`${this.apiUrl}/user/${userId}`);
    }

    getUnreadNotifications(userId: number): Observable<Notification[]> {
        return this.http.get<Notification[]>(`${this.apiUrl}/user/${userId}/unread`);
    }

    getUnreadCount(userId: number): Observable<{ count: number }> {
        return this.http.get<{ count: number }>(`${this.apiUrl}/user/${userId}/unread/count`);
    }

    markAsRead(notificationId: number): Observable<Notification> {
        return this.http.put<Notification>(`${this.apiUrl}/${notificationId}/read`, {});
    }

    markAllAsRead(userId: number): Observable<any> {
        return this.http.put(`${this.apiUrl}/user/${userId}/read-all`, {});
    }
}
