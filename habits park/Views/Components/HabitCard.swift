//
//  HabitCard.swift
//  HabitSpark
//
//  Individual habit card component
//

import SwiftUI

struct HabitCard: View {
    let habit: Habit
    @ObservedObject var store: HabitStore
    
    @State private var isPressed = false
    @State private var showCheckAnimation = false
    
    var body: some View {
        HStack(spacing: Theme.paddingMedium) {
            // Emoji and info
            HStack(spacing: 12) {
                // Emoji circle
                Text(habit.emoji)
                    .font(.title2)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(Theme.color(for: habit.colorTheme).opacity(0.2))
                    )
                
                // Habit info
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        // Streak badge
                        if habit.currentStreak > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                                
                                Text("\(habit.currentStreak)")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(Theme.textSecondary)
                            }
                        }
                        
                        // Last 7 days indicator
                        WeekDotsView(habit: habit)
                    }
                }
            }
            
            Spacer()
            
            // Completion button
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    HapticFeedback.success()
                    store.toggleCompletion(for: habit)
                    
                    if habit.isCompletedToday {
                        showCheckAnimation = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            showCheckAnimation = false
                        }
                    }
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(habit.isCompletedToday ? Theme.color(for: habit.colorTheme) : Color.clear)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Circle()
                                .stroke(
                                    habit.isCompletedToday ? Color.clear : Theme.color(for: habit.colorTheme).opacity(0.5),
                                    lineWidth: 2
                                )
                        )
                    
                    Image(systemName: habit.isCompletedToday ? "checkmark" : "")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(showCheckAnimation ? 1.3 : 1.0)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Theme.textTertiary)
        }
        .padding(Theme.paddingMedium)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                        .stroke(
                            habit.isCompletedToday 
                                ? Theme.color(for: habit.colorTheme).opacity(0.3) 
                                : Color.white.opacity(0.05),
                            lineWidth: 1
                        )
                )
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

// MARK: - Week Dots View

struct WeekDotsView: View {
    let habit: Habit
    
    var body: some View {
        HStack(spacing: 3) {
            ForEach(Date.lastDays(7), id: \.self) { date in
                Circle()
                    .fill(dotColor(for: date))
                    .frame(width: 6, height: 6)
            }
        }
    }
    
    private func dotColor(for date: Date) -> Color {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)
        let isCompleted = habit.isCompletedOn(date: date)
        
        if isCompleted {
            return Theme.color(for: habit.colorTheme)
        } else if isToday {
            return Color.white.opacity(0.3)
        } else {
            return Color.white.opacity(0.1)
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Theme.backgroundGradient
            .ignoresSafeArea()
        
        VStack {
            HabitCard(
                habit: Habit(
                    name: "Morning Exercise",
                    emoji: "🏃",
                    completedDates: [Date(), Date().addingTimeInterval(-86400)],
                    colorTheme: .orange
                ),
                store: HabitStore()
            )
            
            HabitCard(
                habit: Habit(
                    name: "Read for 30 minutes",
                    emoji: "📚",
                    completedDates: [],
                    colorTheme: .blue
                ),
                store: HabitStore()
            )
        }
        .padding()
    }
}
