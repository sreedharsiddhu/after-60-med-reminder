//
//  TimelineScreen.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct TimelineScreen: View {
    @State private var reminderStore: ReminderStore
    @State private var showingAddReminder = false
    @Environment(\.dismiss) private var dismiss
    
    // Auto-scroll target
    @Namespace private var scrollSpace
    
    init(reminderStore: ReminderStore) {
        _reminderStore = State(initialValue: reminderStore)
    }
    
    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()
            
            // Background Center Line (The Spine)
            GeometryReader { geometry in
                Rectangle()
                    .fill(Theme.Colors.timelineLine.opacity(0.3))
                    .frame(width: 4)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
            .ignoresSafeArea()
            
            // Main Timeline ScrollView
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Top spacing
                        Spacer().frame(height: 60)
                        
                        // 24-Hour Loop
                        ForEach(0..<24, id: \.self) { hour in
                            let remindersForHour = reminders(for: hour)
                            
                            VStack(spacing: 0) {
                                if remindersForHour.isEmpty {
                                    EmptyHourView(hour: hour)
                                } else {
                                    ActiveHourView(hour: hour, reminders: remindersForHour, store: reminderStore)
                                }
                            }
                            .id(hour) // For auto-scroll
                        }
                        
                        // Bottom spacing for FAB
                        Spacer().frame(height: 120)
                    }
                }
                .onAppear {
                    // Scroll to current hour + slight offset
                    let currentHour = Calendar.current.component(.hour, from: Date())
                    withAnimation {
                        proxy.scrollTo(currentHour, anchor: .center)
                    }
                }
            }
            
            // Floating Action Button (Fixed Position)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        HapticManager.shared.play(.light)
                        showingAddReminder = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 64)
                            .background(Theme.Colors.accent)
                            .cornerRadius(32)
                            .shadow(color: Theme.Colors.accent.opacity(0.4), radius: 10, y: 5)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .fontWeight(.semibold)
                        Text("Dashboard")
                    }
                    .foregroundColor(Theme.Colors.primaryText)
                }
            }
        }
        .sheet(isPresented: $showingAddReminder) {
            AddReminderView(reminderStore: reminderStore)
        }
    }
    
    // Helper to get reminders for a specific hour
    private func reminders(for hour: Int) -> [Reminder] {
        reminderStore.sortedReminders.filter {
            Calendar.current.component(.hour, from: $0.time) == hour
        }
    }
}

// MARK: - Subviews

struct EmptyHourView: View {
    let hour: Int
    
    var timeString: String {
        String(format: "%02d:00", hour)
    }
    
    var body: some View {
        ZStack {
            // Center Spine Dot
            Circle()
                .fill(Theme.Colors.timelineLine)
                .frame(width: 8, height: 8)
                .background(Theme.Colors.background) // Hide line behind dot
            
            // Time Label (Floating to the left of center)
            HStack {
                Spacer()
                Text(timeString)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.Colors.tertiaryText)
                    .padding(.trailing, 20)
                Spacer()
            }
        }
        .frame(height: 48) // Compact height
    }
}

struct ActiveHourView: View {
    let hour: Int
    let reminders: [Reminder]
    var store: ReminderStore
    
    var timeString: String {
        String(format: "%02d:00", hour)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Time Header (Centered Bubble)
            ZStack {
                Capsule()
                    .fill(Theme.Colors.accent)
                    .frame(width: 80, height: 28)
                    .shadow(color: Theme.Colors.accent.opacity(0.3), radius: 4, y: 2)
                
                Text(timeString)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.bottom, 16)
            
            // Zig-Zag Reminders
            ForEach(Array(reminders.enumerated()), id: \.element.id) { index, reminder in
                ZigZagReminderRow(
                    reminder: reminder,
                    isLeft: index % 2 == 0, // Alternate sides
                    onComplete: {
                        withAnimation {
                            store.markAsTaken(reminder)
                        }
                    },
                    onDelete: {
                        withAnimation {
                            store.deleteReminder(reminder)
                        }
                    }
                )
            }
            .padding(.bottom, 24)
        }
    }
}

struct ZigZagReminderRow: View {
    let reminder: Reminder
    let isLeft: Bool
    let onComplete: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            if isLeft {
                // LEFT SIDE CARD
                ReminderCardContent(reminder: reminder, onComplete: onComplete, onDelete: onDelete)
                    .frame(maxWidth: .infinity)
                
                // Connector
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(reminder.category.color)
                        .frame(height: 2)
                    
                    Circle()
                        .stroke(reminder.category.color, lineWidth: 3)
                        .background(Circle().fill(Theme.Colors.background))
                        .frame(width: 12, height: 12)
                }
                .frame(width: 30) // Fixed connector width
                
                Spacer()
                    .frame(maxWidth: .infinity) // Empty Right Side
            } else {
                // RIGHT SIDE
                Spacer()
                    .frame(maxWidth: .infinity) // Empty Left Side
                
                // Connector
                HStack(spacing: 0) {
                    Circle()
                        .stroke(reminder.category.color, lineWidth: 3)
                        .background(Circle().fill(Theme.Colors.background))
                        .frame(width: 12, height: 12)
                    
                    Rectangle()
                        .fill(reminder.category.color)
                        .frame(height: 2)
                }
                .frame(width: 30)
                
                ReminderCardContent(reminder: reminder, onComplete: onComplete, onDelete: onDelete)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

struct ReminderCardContent: View {
    let reminder: Reminder
    let onComplete: () -> Void
    let onDelete: () -> Void
    
    @State private var showDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(reminder.category.icon)
                    .font(.system(size: 24))
                Spacer()
                if reminder.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.Colors.success)
                }
            }
            
            Text(reminder.title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.Colors.primaryText)
                .strikethrough(reminder.isCompleted)
                .lineLimit(2)
            
            Text(reminder.timeString)
                .font(.system(size: 14))
                .foregroundColor(Theme.Colors.secondaryText)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: reminder.category.color.opacity(0.3), radius: 8, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(reminder.category.color.opacity(0.5), lineWidth: 1)
        )
        .onTapGesture {
            if !reminder.isCompleted {
                HapticManager.shared.play(.medium)
                SoundManager.shared.play(.click)
                onComplete()
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                HapticManager.shared.play(.warning)
                showDeleteAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .alert("Delete this reminder?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                HapticManager.shared.play(.warning)
                SoundManager.shared.play(.delete)
                onDelete()
            }
        } message: {
            Text("This cannot be undone")
        }
    }
}

#Preview {
    NavigationStack {
        let store = ReminderStore()
        store.loadSampleData()
        return TimelineScreen(reminderStore: store)
    }
}
