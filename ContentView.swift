//
//  ContentView.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct ContentView: View {
    @State private var reminderStore = ReminderStore()
    
    var body: some View {
        NavigationStack {
            VisualMatchHome(reminderStore: reminderStore)
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("MarkReminderAsTaken"))) { notification in
                    if let reminderId = notification.userInfo?["reminderId"] as? UUID,
                       let reminder = reminderStore.reminders.first(where: { $0.id == reminderId }) {
                        reminderStore.markAsTaken(reminder)
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
