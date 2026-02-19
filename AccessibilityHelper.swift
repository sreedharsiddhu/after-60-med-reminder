//
//  AccessibilityHelper.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct AccessibilityHelper {
    // Haptic feedback generators
    static let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    static let mediumHaptic = UIImpactFeedbackGenerator(style: .medium)
    static let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)
    static let successHaptic = UINotificationFeedbackGenerator()
    
    // VoiceOver helpers
    static func reminderLabel(for reminder: Reminder) -> String {
        var label = "\(reminder.category.rawValue) reminder: \(reminder.title) at \(reminder.timeString)"
        
        if reminder.isCompleted {
            label += ", completed"
        }
        
        if reminder.recurrence != .none {
            label += ", repeats \(reminder.recurrence.rawValue.lowercased())"
        }
        
        return label
    }
    
    static func reminderHint(for reminder: Reminder, isCompleted: Bool) -> String {
        if isCompleted {
            return "This reminder is already completed"
        } else {
            return "Double tap to mark as taken"
        }
    }
}

// View modifier for enhanced accessibility
struct EnhancedAccessibility: ViewModifier {
    let label: String
    let hint: String?
    let isButton: Bool
    
    func body(content: Content) -> some View {
        content
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(isButton ? [.isButton] : [])
    }
}

extension View {
    func enhancedAccessibility(label: String, hint: String? = nil, isButton: Bool = false) -> some View {
        modifier(EnhancedAccessibility(label: label, hint: hint, isButton: isButton))
    }
}
