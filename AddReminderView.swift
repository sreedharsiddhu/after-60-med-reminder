//
//  AddReminderView.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var reminderStore: ReminderStore
    
    @State private var title: String = ""
    @State private var selectedTime: Date = Date()
    @State private var selectedCategory: ReminderCategory = .other
    @State private var selectedRecurrence: RecurrenceType = .none
    @State private var showingCategoryPicker = false
    
    // Quick suggestion titles
    let suggestions = [
        "Metformin",
        "Insulin",
        "Aspirin",
        "Calcium",
        "Vitamin D",
        "Blood Pressure Meds",
        "Eye Drops",
        "Inhaler",
        "Protein Shake"
    ]
    
    init(reminderStore: ReminderStore) {
        _reminderStore = State(initialValue: reminderStore)
    }
    
    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    // Time Picker
                    VStack(spacing: Theme.Spacing.md) {
                        Text("When?")
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        DatePicker("", selection: $selectedTime, displayedComponents: [.hourAndMinute])
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxHeight: 200)
                    }
                    .padding(Theme.Spacing.cardPadding)
                    .cardStyle()
                    
                    // Category Picker (Grid)
                    VStack(spacing: Theme.Spacing.md) {
                        Text("Type of Medicine/Activity")
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 100), spacing: 12)
                        ], spacing: 12) {
                            ForEach(ReminderCategory.allCases, id: \.self) { category in
                                CategoryButton(
                                    category: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    HapticManager.shared.play(.selection)
                                    selectedCategory = category
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.cardPadding)
                    .cardStyle()
                    
                    // Title Input
                    VStack(spacing: Theme.Spacing.md) {
                        Text("Details (Name/Dose)")
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        TextField("e.g. Metformin 500mg", text: $title)
                            .font(Theme.Typography.body)
                            .padding(Theme.Spacing.md)
                            .background(Theme.Colors.background)
                            .cornerRadius(Theme.CornerRadius.md)
                        
                        // Quick suggestions
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Suggestions")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.Colors.secondaryText)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(suggestions, id: \.self) { suggestion in
                                        Button(action: {
                                            title = suggestion
                                        }) {
                                            Text(suggestion)
                                                .font(Theme.Typography.callout)
                                                .padding(.horizontal, Theme.Spacing.md)
                                                .padding(.vertical, Theme.Spacing.sm)
                                                .background(Theme.Colors.background)
                                                .foregroundColor(Theme.Colors.primaryText)
                                                .cornerRadius(Theme.CornerRadius.md)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.cardPadding)
                    .cardStyle()
                    
                    // Recurrence Picker
                    VStack(spacing: Theme.Spacing.md) {
                        Text("How Often?")
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.Colors.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Picker("Repeat", selection: $selectedRecurrence) {
                            ForEach([RecurrenceType.none, .daily, .weekly, .weekdays], id: \.self) { recurrence in
                                Text(recurrence.rawValue)
                                    .font(Theme.Typography.body)
                                    .tag(recurrence)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(Theme.Spacing.cardPadding)
                    .cardStyle()
                    
                    // Save Button
                    Button(action: saveReminder) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                            Text("Save Reminder")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .primaryButtonStyle()
                    .disabled(!canSave)
                    .opacity(canSave ? 1.0 : 0.5)
                }
                .padding(Theme.Spacing.screenPadding)
            }
            .background(Theme.Colors.background)
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(Theme.Typography.callout)
                }
            }
        }
    }
    
    private func saveReminder() {
        let newReminder = Reminder(
            title: title,
            time: selectedTime,
            category: selectedCategory,
            recurrence: selectedRecurrence
        )
        
        reminderStore.addReminder(newReminder)
        
        HapticManager.shared.play(.success)
        SoundManager.shared.play(.success)
        
        dismiss()
    }
}

struct CategoryButton: View {
    let category: ReminderCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                Text(category.icon)
                    .font(.system(size: 32))
                
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .medium)) // Slightly smaller for grid
                    .foregroundColor(isSelected ? .white : Theme.Colors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 90)
            .background(isSelected ? category.color : Theme.Colors.background)
            .cornerRadius(Theme.CornerRadius.md)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                    .stroke(isSelected ? category.color : Color.black.opacity(0.1), lineWidth: isSelected ? 0 : 1)
            )
            .shadow(color: isSelected ? category.color.opacity(0.4) : .clear, radius: 8, y: 4)
        }
    }
}

#Preview {
    AddReminderView(reminderStore: ReminderStore())
}
