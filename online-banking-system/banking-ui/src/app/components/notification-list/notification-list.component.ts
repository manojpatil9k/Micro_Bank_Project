import { Component, OnInit } from '@angular/core';
import { AuthService } from '../../services/auth.service';
import { NotificationService, Notification } from '../../services/notification.service';

@Component({
    selector: 'app-notification-list',
    templateUrl: './notification-list.component.html',
    styleUrls: ['./notification-list.component.css']
})
export class NotificationListComponent implements OnInit {
    notifications: Notification[] = [];
    unreadCount = 0;
    loading = true;

    constructor(
        private authService: AuthService,
        private notificationService: NotificationService
    ) { }

    ngOnInit(): void {
        this.loadNotifications();
    }

    loadNotifications(): void {
        const user = this.authService.getCurrentUser();
        if (user) {
            this.notificationService.getNotifications(user.id).subscribe({
                next: (notifications) => {
                    this.notifications = notifications;
                    this.loading = false;
                },
                error: (error) => {
                    console.error('Error loading notifications:', error);
                    this.loading = false;
                }
            });

            this.notificationService.getUnreadCount(user.id).subscribe({
                next: (result) => {
                    this.unreadCount = result.count;
                }
            });
        }
    }

    markAsRead(notification: Notification): void {
        if (notification.status === 'UNREAD') {
            this.notificationService.markAsRead(notification.id).subscribe({
                next: () => {
                    notification.status = 'READ';
                    this.unreadCount--;
                },
                error: (error) => console.error('Error marking as read:', error)
            });
        }
    }

    markAllAsRead(): void {
        const user = this.authService.getCurrentUser();
        if (user) {
            this.notificationService.markAllAsRead(user.id).subscribe({
                next: () => {
                    this.notifications.forEach(n => n.status = 'READ');
                    this.unreadCount = 0;
                },
                error: (error) => console.error('Error marking all as read:', error)
            });
        }
    }
}
