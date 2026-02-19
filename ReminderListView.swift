//
//  ReminderListView.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "bell.badge")
                .font(.system(size: 70))
                .foregroundColor(Theme.Colors.secondaryText.opacity(0.5))
            
            Text("No Reminders")
                .font(.system(size: 26, weight: .medium))
                .foregroundColor(Theme.Colors.primaryText)
            
            Text("Tap Add below to create\nyour first reminder")
                .font(.system(size: 18))
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .padding(40)
    }
}

#Preview {
    EmptyStateView()
        .background(Theme.Colors.background)
}
