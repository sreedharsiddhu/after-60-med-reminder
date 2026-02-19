//
//  HomeScreen.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI
import Combine

struct HomeScreen: View {
    @State private var reminderStore: ReminderStore
    @State private var currentTime = Date()
    @State private var showingReminders = false
    @State private var showingAddReminder = false
    @State private var showCelebration = false
    
    // Timer for updating clock
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(reminderStore: ReminderStore) {
        _reminderStore = State(initialValue: reminderStore)
    }
    
    var currentTheme: Theme.TimeOfDayTheme {
        Theme.TimeOfDayTheme.forDate(currentTime)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Dynamic Background
                currentTheme.gradient
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 1.0), value: currentTime)
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Welcome & Clock Section
                    VStack(spacing: 8) {
                        Text(greeting)
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(currentTheme.primaryColor)
                        
                        Text(currentTime.formatted(date: .omitted, time: .shortened))
                            .font(.system(size: 60, weight: .bold)) // Slightly smaller to fit card
                            .foregroundColor(currentTheme.primaryColor)
                            .contentTransition(.numericText())
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // Smart Dashboard Card
                    UpNextCard(
                        reminder: nextReminder,
                        onComplete: { reminder in
                            withAnimation {
                                reminderStore.markAsTaken(reminder)
                                showCelebration = true
                            }
                            
                            // Hide celebration after a delay
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                showCelebration = false
                            }
                        }
                    )
                    .padding(.horizontal, 24)
                    
                    Spacer()
                    
                    // Action Buttons
                    VStack(spacing: 20) {
                        // Main CTA: View Timeline
                        Button(action: {
                            let haptic = UIImpactFeedbackGenerator(style: .medium)
                            haptic.impactOccurred()
                            showingReminders = true
                        }) {
                            HStack(spacing: 12) {
                                Text("Full Schedule")
                                    .font(.system(size: 24, weight: .semibold))
                                Image(systemName: "calendar")
                                    .font(.system(size: 24))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(currentTheme.primaryColor)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                        }
                        
                        // Secondary: Add Reminder
                        Button(action: {
                            let haptic = UIImpactFeedbackGenerator(style: .light)
                            haptic.impactOccurred()
                            showingAddReminder = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 20))
                                Text("Add New Reminder")
                                    .font(.system(size: 20, weight: .medium))
                            }
                            .foregroundColor(currentTheme.primaryColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(.white.opacity(0.6))
                            .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 50)
                }
                
                // Celebration Overlay
                if showCelebration {
                    ConfettiView()
                        .allowsHitTesting(false)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showingReminders) {
                TimelineScreen(reminderStore: reminderStore)
            }
            .sheet(isPresented: $showingAddReminder) {
                AddReminderView(reminderStore: reminderStore)
            }
            .onReceive(timer) { _ in
                withAnimation {
                    currentTime = Date()
                }
            }
        }
    }
    
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: currentTime)
        switch hour {
        case 0..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        case 17..<20:
            return "Good Evening"
        default:
            return "Good Night"
        }
    }
    
    // Logic to find the SINGLE most important reminder
    var nextReminder: Reminder? {
        // 1. Check for overdue/due today, sorted by time
        if let upcoming = reminderStore.todayReminders.first(where: { !$0.isCompleted }) {
            return upcoming
        }
        
        // 2. If nothing today, stay empty or check tomorrow?
        // Logic: "All caught up" is better than showing tomorrow's tasks too early
        return nil
    }
    
    var todayRemindersCount: Int {
        reminderStore.todayReminders.filter { !$0.isCompleted }.count
    }
}

#Preview {
    let store = ReminderStore()
    store.loadSampleData()
    return HomeScreen(reminderStore: store)
}
