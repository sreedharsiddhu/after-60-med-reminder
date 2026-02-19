//
//  NotificationManager.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import Foundation
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    // MARK: - Permission Request
    
    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("Error requesting notification permission: \(error)")
            return false
        }
    }
    
    func checkPermissionStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Schedule Notifications
    
    func scheduleNotification(for reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.category.icon + " Reminder"
        content.body = reminder.title
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "REMINDER_CATEGORY"
        content.userInfo = ["reminderId": reminder.id.uuidString]
        
        // Create trigger based on reminder time
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminder.time
        )
        
        let trigger: UNNotificationTrigger
        
        switch reminder.recurrence {
        case .none:
            trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        case .daily:
            let dailyComponents = DateComponents(hour: components.hour, minute: components.minute)
            trigger = UNCalendarNotificationTrigger(dateMatching: dailyComponents, repeats: true)
        case .weekly:
            let weeklyComponents = DateComponents(
                hour: components.hour,
                minute: components.minute,
                weekday: components.weekday
            )
            trigger = UNCalendarNotificationTrigger(dateMatching: weeklyComponents, repeats: true)
        case .weekdays:
            // Schedule for weekdays (Monday-Friday)
            // Note: This creates 5 separate notifications
            scheduleWeekdayNotifications(for: reminder, with: components)
            return
        case .custom:
            // Schedule for custom days
            if let customDays = reminder.customDays {
                scheduleCustomDayNotifications(for: reminder, with: components, days: customDays)
            }
            return
        }
        
        let request = UNNotificationRequest(
            identifier: reminder.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    private func scheduleWeekdayNotifications(for reminder: Reminder, with components: DateComponents) {
        for weekday in 2...6 { // Monday (2) to Friday (6)
            let content = UNMutableNotificationContent()
            content.title = reminder.category.icon + " Reminder"
            content.body = reminder.title
            content.sound = .default
            content.badge = 1
            content.categoryIdentifier = "REMINDER_CATEGORY"
            content.userInfo = ["reminderId": reminder.id.uuidString]
            
            let weekdayComponents = DateComponents(
                hour: components.hour,
                minute: components.minute,
                weekday: weekday
            )
            
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: weekdayComponents,
                repeats: true
            )
            
            let request = UNNotificationRequest(
                identifier: "\(reminder.id.uuidString)-\(weekday)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    private func scheduleCustomDayNotifications(for reminder: Reminder, with components: DateComponents, days: [Int]) {
        for day in days {
            let content = UNMutableNotificationContent()
            content.title = reminder.category.icon + " Reminder"
            content.body = reminder.title
            content.sound = .default
            content.badge = 1
            content.categoryIdentifier = "REMINDER_CATEGORY"
            content.userInfo = ["reminderId": reminder.id.uuidString]
            
            // Convert 0-6 to 1-7 (iOS weekday format)
            let weekday = day == 0 ? 1 : day + 1
            
            let customComponents = DateComponents(
                hour: components.hour,
                minute: components.minute,
                weekday: weekday
            )
            
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: customComponents,
                repeats: true
            )
            
            let request = UNNotificationRequest(
                identifier: "\(reminder.id.uuidString)-\(day)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    func cancelNotification(for reminderId: UUID) {
        let identifier = reminderId.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        
        // Also remove weekday/custom day variants
        for i in 0...6 {
            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: ["\(identifier)-\(i)"]
            )
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Notification Actions
    
    func setupNotificationActions() {
        let markAsTakenAction = UNNotificationAction(
            identifier: "MARK_TAKEN",
            title: "Mark as Taken",
            options: [.foreground]
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE",
            title: "Snooze 10 min",
            options: []
        )
        
        let category = UNNotificationCategory(
            identifier: "REMINDER_CATEGORY",
            actions: [markAsTakenAction, snoozeAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        if let reminderIdString = userInfo["reminderId"] as? String,
           let reminderId = UUID(uuidString: reminderIdString) {
            
            switch response.actionIdentifier {
            case "MARK_TAKEN":
                // Post notification to mark reminder as taken
                NotificationCenter.default.post(
                    name: NSNotification.Name("MarkReminderAsTaken"),
                    object: nil,
                    userInfo: ["reminderId": reminderId]
                )
                
            case "SNOOZE":
                // Snooze for 10 minutes
                snoozeNotification(reminderId: reminderId)
                
            case UNNotificationDefaultActionIdentifier:
                // User tapped the notification
                NotificationCenter.default.post(
                    name: NSNotification.Name("OpenReminder"),
                    object: nil,
                    userInfo: ["reminderId": reminderId]
                )
                
            default:
                break
            }
        }
        
        completionHandler()
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    private func snoozeNotification(reminderId: UUID) {
        let content = UNMutableNotificationContent()
        content.title = "⏰ Reminder"
        content.body = "Snoozed reminder"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "REMINDER_CATEGORY"
        content.userInfo = ["reminderId": reminderId.uuidString]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 600, repeats: false) // 10 minutes
        
        let request = UNNotificationRequest(
            identifier: "snooze-\(reminderId.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}
