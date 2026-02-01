//
//  Habit.swift
//  HabitSpark
//
//  Core data model for habit tracking
//

import Foundation

/// Represents a single habit with tracking information
struct Habit: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var emoji: String
    var createdAt: Date
    var completedDates: [Date]
    var goalDescription: String
    var reminderTime: Date?
    var colorTheme: HabitColor
    
    init(
        id: UUID = UUID(),
        name: String,
        emoji: String = "⭐️",
        createdAt: Date = Date(),
        completedDates: [Date] = [],
        goalDescription: String = "",
        reminderTime: Date? = nil,
        colorTheme: HabitColor = .orange
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.createdAt = createdAt
        self.completedDates = completedDates
        self.goalDescription = goalDescription
        self.reminderTime = reminderTime
        self.colorTheme = colorTheme
    }
    
    /// Check if the habit was completed on a specific date
    func isCompletedOn(date: Date) -> Bool {
        let calendar = Calendar.current
        return completedDates.contains { completedDate in
            calendar.isDate(completedDate, inSameDayAs: date)
        }
    }
    
    /// Check if the habit is completed today
    var isCompletedToday: Bool {
        isCompletedOn(date: Date())
    }
    
    /// Calculate the current streak
    var currentStreak: Int {
        guard !completedDates.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let sortedDates = completedDates.sorted(by: >)
        let today = calendar.startOfDay(for: Date())
        
        var streak = 0
        var currentDate = today
        
        // Check if today is completed, if not, start from yesterday
        let isTodayCompleted = sortedDates.contains { calendar.isDate($0, inSameDayAs: today) }
        
        if !isTodayCompleted {
            currentDate = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        }
        
        for date in sortedDates {
            let dayStart = calendar.startOfDay(for: date)
            
            if calendar.isDate(dayStart, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if dayStart < currentDate {
                break
            }
        }
        
        return streak
    }
    
    /// Calculate the longest streak ever achieved
    var longestStreak: Int {
        guard !completedDates.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let sortedDates = completedDates.map { calendar.startOfDay(for: $0) }.sorted()
        
        var longest = 1
        var current = 1
        
        for i in 1..<sortedDates.count {
            let previousDate = sortedDates[i - 1]
            let currentDate = sortedDates[i]
            
            // Skip duplicate dates
            if calendar.isDate(previousDate, inSameDayAs: currentDate) {
                continue
            }
            
            let daysDifference = calendar.dateComponents([.day], from: previousDate, to: currentDate).day ?? 0
            
            if daysDifference == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        
        return longest
    }
    
    /// Total completions
    var totalCompletions: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(completedDates.map { calendar.startOfDay(for: $0) })
        return uniqueDays.count
    }
    
    /// Completion rate (percentage)
    var completionRate: Double {
        let calendar = Calendar.current
        let startOfCreation = calendar.startOfDay(for: createdAt)
        let today = calendar.startOfDay(for: Date())
        
        let daysSinceCreation = calendar.dateComponents([.day], from: startOfCreation, to: today).day ?? 0
        let totalDays = max(daysSinceCreation + 1, 1)
        
        return Double(totalCompletions) / Double(totalDays) * 100
    }
}

/// Color themes for habits
enum HabitColor: String, Codable, CaseIterable {
    case orange
    case blue
    case green
    case purple
    case pink
    case teal
    case red
    case yellow
    
    var name: String {
        rawValue.capitalized
    }
}
