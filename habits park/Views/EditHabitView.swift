//
//  EditHabitView.swift
//  HabitSpark
//
//  Screen for editing an existing habit
//

import SwiftUI

struct EditHabitView: View {
    let habit: Habit
    @ObservedObject var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var selectedEmoji: String
    @State private var selectedColor: HabitColor
    @State private var goalDescription: String
    @State private var showEmojiPicker = false
    
    private let emojis = [
        "⭐️", "🔥", "💪", "🏃", "📚", "💧", "🧘", "😴",
        "🎯", "✍️", "🎨", "🎵", "💰", "🥗", "💊", "🧠",
        "❤️", "🌟", "🚀", "🌱", "☀️", "🏋️", "🧘‍♀️", "📝"
    ]
    
    init(habit: Habit, store: HabitStore) {
        self.habit = habit
        self.store = store
        _name = State(initialValue: habit.name)
        _selectedEmoji = State(initialValue: habit.emoji)
        _selectedColor = State(initialValue: habit.colorTheme)
        _goalDescription = State(initialValue: habit.goalDescription)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.paddingLarge) {
                        // Emoji selector
                        emojiSelector
                        
                        // Habit name
                        nameSection
                        
                        // Color picker
                        colorSection
                        
                        // Goal description
                        goalSection
                        
                        // Save button
                        saveButton
                    }
                    .padding(Theme.paddingMedium)
                }
            }
            .navigationTitle("Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Theme.textSecondary)
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.clear, for: .navigationBar)
        }
    }
    
    // MARK: - Emoji Selector
    
    private var emojiSelector: some View {
        VStack(spacing: Theme.paddingMedium) {
            Button {
                withAnimation(.spring()) {
                    showEmojiPicker.toggle()
                }
                HapticFeedback.light()
            } label: {
                Text(selectedEmoji)
                    .font(.system(size: 60))
                    .frame(width: 100, height: 100)
                    .background(
                        Circle()
                            .fill(Theme.color(for: selectedColor).opacity(0.2))
                    )
                    .overlay(
                        Circle()
                            .stroke(Theme.color(for: selectedColor).opacity(0.5), lineWidth: 2)
                    )
            }
            
            Text("Tap to change emoji")
                .font(.caption)
                .foregroundColor(Theme.textTertiary)
            
            if showEmojiPicker {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
                    ForEach(emojis, id: \.self) { emoji in
                        Button {
                            withAnimation(.spring()) {
                                selectedEmoji = emoji
                                showEmojiPicker = false
                            }
                            HapticFeedback.selection()
                        } label: {
                            Text(emoji)
                                .font(.title)
                                .frame(width: 40, height: 40)
                                .background(
                                    Circle()
                                        .fill(selectedEmoji == emoji ? Theme.color(for: selectedColor).opacity(0.3) : Color.clear)
                                )
                        }
                    }
                }
                .padding()
                .cardStyle()
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
    }
    
    // MARK: - Name Section
    
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingSmall) {
            Text("Habit Name")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            TextField("e.g., Morning Exercise", text: $name)
                .font(.body)
                .foregroundColor(Theme.textPrimary)
                .padding()
                .background(Theme.inputBackground)
                .cornerRadius(Theme.cornerRadiusMedium)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusMedium)
                        .stroke(name.isValidInput ? Theme.color(for: selectedColor).opacity(0.5) : Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
    
    // MARK: - Color Section
    
    private var colorSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingSmall) {
            Text("Color Theme")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(HabitColor.allCases, id: \.self) { color in
                        Button {
                            withAnimation(.spring()) {
                                selectedColor = color
                            }
                            HapticFeedback.selection()
                        } label: {
                            VStack(spacing: 6) {
                                Circle()
                                    .fill(Theme.color(for: color))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                                    )
                                    .scaleEffect(selectedColor == color ? 1.1 : 1.0)
                                
                                Text(color.name)
                                    .font(.caption2)
                                    .foregroundColor(selectedColor == color ? Theme.textPrimary : Theme.textTertiary)
                            }
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
            }
        }
    }
    
    // MARK: - Goal Section
    
    private var goalSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingSmall) {
            Text("Goal (Optional)")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            TextField("e.g., Exercise for 30 minutes daily", text: $goalDescription)
                .font(.body)
                .foregroundColor(Theme.textPrimary)
                .padding()
                .background(Theme.inputBackground)
                .cornerRadius(Theme.cornerRadiusMedium)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusMedium)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
    
    // MARK: - Save Button
    
    private var saveButton: some View {
        Button {
            saveHabit()
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("Save Changes")
            }
            .primaryButtonStyle()
        }
        .disabled(!name.isValidInput)
        .opacity(name.isValidInput ? 1 : 0.5)
        .padding(.top, Theme.paddingMedium)
    }
    
    // MARK: - Actions
    
    private func saveHabit() {
        guard name.isValidInput else { return }
        
        HapticFeedback.success()
        
        var updatedHabit = habit
        updatedHabit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedHabit.emoji = selectedEmoji
        updatedHabit.colorTheme = selectedColor
        updatedHabit.goalDescription = goalDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        store.updateHabit(updatedHabit)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    EditHabitView(
        habit: Habit(
            name: "Morning Exercise",
            emoji: "🏃",
            colorTheme: .orange
        ),
        store: HabitStore()
    )
}
