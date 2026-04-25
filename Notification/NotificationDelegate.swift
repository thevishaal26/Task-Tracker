//
//  NotificationDelegate.swift
//  TaskTracker
//
//  Created by Ground 4 on 11/04/26.
//

//
//  NotificationDelegate.swift
//  TaskTracker
//

import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    
    // Show notification even when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        print("🔔 Notification received in foreground: \(notification.request.content.body)")
        completionHandler([.banner, .sound])
    }
    
    // Handle tap on notification
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        print("👆 Notification tapped: \(response.notification.request.identifier)")
        completionHandler()
    }
}
