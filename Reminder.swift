//
//  Reminder.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import Foundation
import SwiftUI

enum ReminderCategory: String, Codable, CaseIterable {
    case pill = "Pill"
    case tonic = "Tonic"
    case injection = "Injection"
    case powder = "Powder"
    case drops = "Drops"
    case inhaler = "Inhaler"
    case topical = "Cream"
    case device = "Device"
    case food = "Food"
    case exercise = "Exercise"
    case doctor = "Doctor"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .pill: return "💊"
        case .tonic: return "🧴"
        case .injection: return "💉"
        case .powder: return "🥄"
        case .drops: return "💧"
        case .inhaler: return "💨"
        case .topical: return "🧴"
        case .device: return "🩺"
        case .food: return "🍽️"
        case .exercise: return "🚶"
        case .doctor: return "🏥"
        case .other: return "📝"
        }
    }
    
    var color: Color {
        switch self {
        case .pill: return Color(hex: "4A90E2") // Blue
        case .tonic: return Color(hex: "F5A623") // Orange
        case .injection: return Color(hex: "D0021B") // Red
        case .powder: return Color(hex: "8B572A") // Brown
        case .drops: return Color(hex: "50E3C2") // Teal
        case .inhaler: return Color(hex: "BD10E0") // Purple
        case .topical: return Color(hex: "F8E71C") // Yellow
        case .device: return Color(hex: "9013FE") // Violet
        case .food: return Color(hex: "7ED321") // Green
        case .exercise: return Color(hex: "417505") // Dark Green
        case .doctor: return Color(hex: "D0021B") // Red
        case .other: return Color(hex: "9B9B9B") // Gray
        }
    }
}

enum RecurrenceType: String, Codable {
    case none = "Once"
    case daily = "Every Day"
    case weekly = "Every Week"
    case weekdays = "Weekdays"
    case custom = "Custom"
}

struct Reminder: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var time: Date
    var category: ReminderCategory
    var recurrence: RecurrenceType
    var customDays: [Int]? // For custom recurrence (0 = Sunday, 6 = Saturday)
    var isCompleted: Bool
    var soundName: String
    var createdAt: Date
    var completedAt: Date?
    
    init(
        id: UUID = UUID(),
        title: String,
        time: Date,
        category: ReminderCategory = .other,
        recurrence: RecurrenceType = .none,
        customDays: [Int]? = nil,
        isCompleted: Bool = false,
        soundName: String = "default",
        createdAt: Date = Date(),
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.time = time
        self.category = category
        self.recurrence = recurrence
        self.customDays = customDays
        self.isCompleted = isCompleted
        self.soundName = soundName
        self.createdAt = createdAt
        self.completedAt = completedAt
    }
    
    // Check if reminder should occur today
    var shouldOccurToday: Bool {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date()) - 1 // Convert to 0-6
        
        switch recurrence {
        case .none:
            return calendar.isDateInToday(time)
        case .daily:
            return true
        case .weekly:
            let reminderDay = calendar.component(.weekday, from: time) - 1
            return today == reminderDay
        case .weekdays:
            return today >= 1 && today <= 5
        case .custom:
            return customDays?.contains(today) ?? false
        }
    }
    
    // Get next occurrence date
    func nextOccurrence(after date: Date = Date()) -> Date? {
        let calendar = Calendar.current
        
        switch recurrence {
        case .none:
            return time > date ? time : nil
        case .daily:
            if time > date {
                return time
            }
            return calendar.date(byAdding: .day, value: 1, to: time)
        case .weekly:
            if time > date {
                return time
            }
            return calendar.date(byAdding: .weekOfYear, value: 1, to: time)
        case .weekdays, .custom:
            // Find next valid day
            var nextDate = time
            for _ in 0..<7 {
                if nextDate > date {
                    let weekday = calendar.component(.weekday, from: nextDate) - 1
                    if recurrence == .weekdays {
                        if weekday >= 1 && weekday <= 5 {
                            return nextDate
                        }
                    } else if let days = customDays, days.contains(weekday) {
                        return nextDate
                    }
                }
                nextDate = calendar.date(byAdding: .day, value: 1, to: nextDate)!
            }
            return nil
        }
    }
    
    // Get time string for display
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
    
    // Check if reminder is in the past
    var isPast: Bool {
        return time < Date() && !isCompleted
    }
}
