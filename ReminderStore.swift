//
//  ReminderStore.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import Foundation
import SwiftUI
import WidgetKit

@Observable
class ReminderStore {
    var reminders: [Reminder] = [] {
        didSet {
            saveReminders()
        }
    }
    
    private let notificationManager = NotificationManager.shared
    private let saveKey = "SavedReminders"
    
    init() {
        loadReminders()
    }
    
    // MARK: - CRUD Operations
    
    func addReminder(_ reminder: Reminder) {
        reminders.append(reminder)
        notificationManager.scheduleNotification(for: reminder)
    }
    
    func updateReminder(_ reminder: Reminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
            // Reschedule notification
            notificationManager.cancelNotification(for: reminder.id)
            notificationManager.scheduleNotification(for: reminder)
        }
    }
    
    func deleteReminder(_ reminder: Reminder) {
        reminders.removeAll { $0.id == reminder.id }
        notificationManager.cancelNotification(for: reminder.id)
    }
    
    func deleteReminder(at offsets: IndexSet) {
        for index in offsets {
            let reminder = reminders[index]
            notificationManager.cancelNotification(for: reminder.id)
        }
        reminders.remove(atOffsets: offsets)
    }
    
    func markAsTaken(_ reminder: Reminder) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            var updatedReminder = reminder
            updatedReminder.isCompleted = true
            updatedReminder.completedAt = Date()
            
            // If recurring, schedule next occurrence
            if reminder.recurrence != .none {
                if let nextDate = reminder.nextOccurrence() {
                    var nextReminder = reminder
                    nextReminder.id = UUID()
                    nextReminder.time = nextDate
                    nextReminder.isCompleted = false
                    nextReminder.completedAt = nil
                    addReminder(nextReminder)
                }
            }
            
            reminders[index] = updatedReminder
        }
    }
    
    // MARK: - Filtering & Sorting
    
    var todayReminders: [Reminder] {
        let calendar = Calendar.current
        return reminders.filter { reminder in
            calendar.isDateInToday(reminder.time) || reminder.shouldOccurToday
        }.sorted { $0.time < $1.time }
    }
    
    var upcomingReminders: [Reminder] {
        reminders.filter { $0.time > Date() }
            .sorted { $0.time < $1.time }
    }
    
    var completedReminders: [Reminder] {
        reminders.filter { $0.isCompleted }
            .sorted { $0.completedAt ?? $0.time > $1.completedAt ?? $1.time }
    }
    
    var sortedReminders: [Reminder] {
        reminders.sorted { $0.time < $1.time }
    }
    
    var nextReminder: Reminder? {
        reminders
            .filter { !$0.isCompleted }
            .sorted { $0.time < $1.time }
            .first
    }
    
    func reminders(for date: Date) -> [Reminder] {
        let calendar = Calendar.current
        return reminders.filter { reminder in
            calendar.isDate(reminder.time, inSameDayAs: date) || 
            (reminder.recurrence != .none && reminder.shouldOccurToday)
        }.sorted { $0.time < $1.time }
    }
    
    // MARK: - Persistence
    
    private func getDocumentsDirectory() -> URL {
        // Use App Group container if available, fallback to documents for testing
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.after60.data") {
            return url
        }
        print("WARNING: App Group container not found. Falling back to Documents directory.")
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private func saveReminders() {
        let filename = getDocumentsDirectory().appendingPathComponent(saveKey)
        
        do {
            let data = try JSONEncoder().encode(reminders)
            try data.write(to: filename, options: [.atomic, .completeFileProtection])
            
            // Reload widget timeline
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            print("Unable to save reminders: \(error.localizedDescription)")
        }
    }
    
    private func loadReminders() {
        let filename = getDocumentsDirectory().appendingPathComponent(saveKey)
        
        do {
            let data = try Data(contentsOf: filename)
            reminders = try JSONDecoder().decode([Reminder].self, from: data)
            
            // Clean up completed one-time reminders older than 7 days
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
            reminders.removeAll { reminder in
                reminder.isCompleted && 
                reminder.recurrence == .none && 
                (reminder.completedAt ?? reminder.time) < weekAgo
            }
        } catch {
            print("Unable to load reminders: \(error.localizedDescription)")
            reminders = []
        }
    }
    
    // MARK: - Sample Data
    
    func loadSampleData() {
        let now = Date()
        let calendar = Calendar.current
        
        let samples = [
            Reminder(
                title: "Take Metformin",
                time: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: now)!,
                category: .pill,
                recurrence: .daily
            ),
            Reminder(
                title: "Breakfast",
                time: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now)!,
                category: .food,
                recurrence: .daily
            ),
            Reminder(
                title: "Morning Walk",
                time: calendar.date(bySettingHour: 10, minute: 30, second: 0, of: now)!,
                category: .exercise,
                recurrence: .daily
            ),
            Reminder(
                title: "Doctor's Appointment",
                time: calendar.date(byAdding: .day, value: 2, to: now)!,
                category: .doctor,
                recurrence: .none
            )
        ]
        
        for sample in samples {
            addReminder(sample)
        }
    }
}
