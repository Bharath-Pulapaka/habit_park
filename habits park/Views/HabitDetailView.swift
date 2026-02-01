//
//  HabitDetailView.swift
//  HabitSpark
//
//  Detailed view for a single habit with progress and statistics
//

import SwiftUI

struct HabitDetailView: View {
    let habit: Habit
    @ObservedObject var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var selectedMonth = Date()
    
    private var currentHabit: Habit {
        store.habits.first { $0.id == habit.id } ?? habit
    }
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.paddingLarge) {
                    // Header card
                    headerCard
                    
                    // Quick actions
                    quickActionsSection
                    
                    // Statistics
                    statsSection
                    
                    // Calendar view
                    calendarSection
                    
                    // Motivation section
                    motivationSection
                    
                    // Danger zone
                    dangerZone
                }
                .padding(Theme.paddingMedium)
                .padding(.bottom, Theme.paddingXLarge)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showEditSheet = true
                } label: {
                    Image(systemName: "pencil")
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditHabitView(habit: currentHabit, store: store)
        }
        .alert("Delete Habit", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                store.deleteHabit(currentHabit)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete '\(currentHabit.name)'? This action cannot be undone.")
        }
    }
    
    // MARK: - Header Card
    
    private var headerCard: some View {
        VStack(spacing: Theme.paddingMedium) {
            // Emoji and name
            HStack(spacing: Theme.paddingMedium) {
                Text(currentHabit.emoji)
                    .font(.system(size: 50))
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(Theme.color(for: currentHabit.colorTheme).opacity(0.2))
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(currentHabit.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    if !currentHabit.goalDescription.isEmpty {
                        Text(currentHabit.goalDescription)
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(2)
                    }
                    
                    Text("Started \(currentHabit.createdAt.relativeString)")
                        .font(.caption)
                        .foregroundColor(Theme.textTertiary)
                }
                
                Spacer()
            }
            
            // Current streak highlight
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Streak")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                    
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text("\(currentHabit.currentStreak)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.color(for: currentHabit.colorTheme))
                        
                        Text(currentHabit.currentStreak == 1 ? "day" : "days")
                            .font(.headline)
                            .foregroundColor(Theme.textSecondary)
                        
                        if currentHabit.currentStreak >= 3 {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                                .font(.title2)
                        }
                    }
                }
                
                Spacer()
                
                // Completion status today
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Today")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                    
                    if currentHabit.isCompletedToday {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Done!")
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    } else {
                        Text("Not yet")
                            .foregroundColor(Theme.textTertiary)
                    }
                }
            }
        }
        .cardStyle()
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        HStack(spacing: Theme.paddingMedium) {
            Button {
                withAnimation(.spring()) {
                    HapticFeedback.success()
                    store.toggleCompletion(for: currentHabit)
                }
            } label: {
                HStack {
                    Image(systemName: currentHabit.isCompletedToday ? "arrow.uturn.backward" : "checkmark")
                    Text(currentHabit.isCompletedToday ? "Undo" : "Complete")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    currentHabit.isCompletedToday
                        ? LinearGradient(colors: [.gray, .gray.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                        : Theme.gradient(for: currentHabit.colorTheme)
                )
                .cornerRadius(Theme.cornerRadiusMedium)
            }
        }
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            Text("Statistics")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Theme.paddingMedium) {
                DetailStatCard(
                    icon: "flame.fill",
                    title: "Best Streak",
                    value: "\(currentHabit.longestStreak)",
                    subtitle: "days",
                    color: .orange
                )
                
                DetailStatCard(
                    icon: "checkmark.circle.fill",
                    title: "Total Done",
                    value: "\(currentHabit.totalCompletions)",
                    subtitle: "times",
                    color: .green
                )
                
                DetailStatCard(
                    icon: "chart.pie.fill",
                    title: "Success Rate",
                    value: currentHabit.completionRate.percentageString,
                    subtitle: "overall",
                    color: .blue
                )
                
                DetailStatCard(
                    icon: "calendar",
                    title: "Active For",
                    value: "\(daysSinceCreation)",
                    subtitle: "days",
                    color: .purple
                )
            }
        }
    }
    
    private var daysSinceCreation: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: currentHabit.createdAt, to: Date()).day ?? 0
        return max(days + 1, 1)
    }
    
    // MARK: - Calendar Section
    
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            HStack {
                Text("History")
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                // Month navigation
                HStack(spacing: 16) {
                    Button {
                        withAnimation {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(Theme.textSecondary)
                    }
                    
                    Text(selectedMonth.formatted(as: "MMM yyyy"))
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                    
                    Button {
                        withAnimation {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .disabled(Calendar.current.isDate(selectedMonth, equalTo: Date(), toGranularity: .month))
                }
            }
            
            // Calendar grid
            CalendarGridView(habit: currentHabit, month: selectedMonth, store: store)
        }
        .cardStyle()
    }
    
    // MARK: - Motivation Section
    
    private var motivationSection: some View {
        VStack(spacing: Theme.paddingMedium) {
            Image(systemName: motivationIcon)
                .font(.system(size: 40))
                .foregroundStyle(Theme.gradient(for: currentHabit.colorTheme))
            
            Text(motivationMessage)
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
            
            Text(motivationSubtitle)
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.paddingLarge)
        .cardStyle()
    }
    
    private var motivationIcon: String {
        let streak = currentHabit.currentStreak
        if streak >= 30 { return "crown.fill" }
        if streak >= 14 { return "star.fill" }
        if streak >= 7 { return "flame.fill" }
        if streak >= 3 { return "bolt.fill" }
        return "sparkles"
    }
    
    private var motivationMessage: String {
        let streak = currentHabit.currentStreak
        if streak >= 30 { return "Legendary! 👑" }
        if streak >= 14 { return "On Fire! 🔥" }
        if streak >= 7 { return "One Week Strong!" }
        if streak >= 3 { return "Building Momentum!" }
        if streak > 0 { return "Great Start!" }
        return "Let's Get Started!"
    }
    
    private var motivationSubtitle: String {
        let streak = currentHabit.currentStreak
        if streak >= 30 { return "You've achieved master level consistency!" }
        if streak >= 14 { return "Two weeks of dedication. Unstoppable!" }
        if streak >= 7 { return "A full week! You're building a real habit." }
        if streak >= 3 { return "Three days in! Keep this energy going." }
        if streak > 0 { return "Every journey begins with a single step." }
        return "Complete today to start your streak!"
    }
    
    // MARK: - Danger Zone
    
    private var dangerZone: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            Text("Danger Zone")
                .font(.headline)
                .foregroundColor(.red.opacity(0.8))
            
            Button {
                HapticFeedback.error()
                showDeleteAlert = true
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Delete Habit")
                }
                .font(.headline)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(Theme.cornerRadiusMedium)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusMedium)
                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Detail Stat Card

struct DetailStatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadiusMedium)
    }
}

// MARK: - Calendar Grid View

struct CalendarGridView: View {
    let habit: Habit
    let month: Date
    @ObservedObject var store: HabitStore
    
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        VStack(spacing: 8) {
            // Weekday headers
            HStack {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Days grid
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(daysInMonth(), id: \.self) { day in
                    if let date = day {
                        DayCell(
                            date: date,
                            isCompleted: habit.isCompletedOn(date: date),
                            isToday: Calendar.current.isDateInToday(date),
                            isFuture: date > Date(),
                            habitColor: habit.colorTheme
                        ) {
                            if date <= Date() {
                                store.toggleCompletion(for: habit, on: date)
                                HapticFeedback.selection()
                            }
                        }
                    } else {
                        Text("")
                            .frame(width: 32, height: 32)
                    }
                }
            }
        }
    }
    
    private func daysInMonth() -> [Date?] {
        let calendar = Calendar.current
        
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month)),
              let monthRange = calendar.range(of: .day, in: .month, for: month) else {
            return []
        }
        
        let firstWeekday = calendar.component(.weekday, from: monthStart)
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        for day in monthRange {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                days.append(date)
            }
        }
        
        return days
    }
}

// MARK: - Day Cell

struct DayCell: View {
    let date: Date
    let isCompleted: Bool
    let isToday: Bool
    let isFuture: Bool
    let habitColor: HabitColor
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.caption)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(foregroundColor)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(backgroundColor)
                )
                .overlay(
                    Circle()
                        .stroke(isToday ? Theme.color(for: habitColor) : Color.clear, lineWidth: 2)
                )
        }
        .disabled(isFuture)
    }
    
    private var foregroundColor: Color {
        if isCompleted { return .white }
        if isFuture { return Theme.textTertiary }
        return Theme.textSecondary
    }
    
    private var backgroundColor: Color {
        if isCompleted { return Theme.color(for: habitColor) }
        return Color.clear
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HabitDetailView(
            habit: Habit(
                name: "Morning Exercise",
                emoji: "🏃",
                completedDates: [
                    Date(),
                    Date().addingTimeInterval(-86400),
                    Date().addingTimeInterval(-86400 * 2),
                    Date().addingTimeInterval(-86400 * 3)
                ],
                goalDescription: "Exercise for at least 30 minutes",
                colorTheme: .orange
            ),
            store: HabitStore()
        )
    }
}
