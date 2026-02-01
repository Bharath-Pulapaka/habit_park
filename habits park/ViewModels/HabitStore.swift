//
//  HabitStore.swift
//  HabitSpark
//
//  ViewModel for managing habits with persistence
//

import Foundation
import SwiftUI
import Combine

/// Main ViewModel for managing habits
class HabitStore: ObservableObject {
    @Published var habits: [Habit] = [] {
        didSet {
            saveHabits()
        }
    }
    
    @Published var isPremium: Bool = false
    
    private let habitsKey = "habitspark_habits"
    private let premiumKey = "habitspark_premium"
    private let maxFreeHabits = 3
    
    init() {
        loadHabits()
        loadPremiumStatus()
    }
    
    // MARK: - Persistence
    
    /// Save habits to UserDefaults
    private func saveHabits() {
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: habitsKey)
        }
    }
    
    /// Load habits from UserDefaults
    private func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: habitsKey),
           let decoded = try? JSONDecoder().decode([Habit].self, from: data) {
            habits = decoded
        }
    }
    
    /// Load premium status
    private func loadPremiumStatus() {
        isPremium = UserDefaults.standard.bool(forKey: premiumKey)
    }
    
    /// Toggle premium status (for demo purposes)
    func togglePremium() {
        isPremium.toggle()
        UserDefaults.standard.set(isPremium, forKey: premiumKey)
    }
    
    // MARK: - Habit Management
    
    /// Check if user can add more habits
    var canAddHabit: Bool {
        isPremium || habits.count < maxFreeHabits
    }
    
    /// Remaining free habit slots
    var remainingFreeSlots: Int {
        max(0, maxFreeHabits - habits.count)
    }
    
    /// Add a new habit
    func addHabit(_ habit: Habit) {
        guard canAddHabit else { return }
        habits.append(habit)
    }
    
    /// Update an existing habit
    func updateHabit(_ habit: Habit) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
        }
    }
    
    /// Delete a habit
    func deleteHabit(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
    }
    
    /// Delete habits at offsets (for List)
    func deleteHabits(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
    }
    
    /// Move habits (for reordering)
    func moveHabits(from source: IndexSet, to destination: Int) {
        habits.move(fromOffsets: source, toOffset: destination)
    }
    
    /// Toggle completion for a habit on a specific date
    func toggleCompletion(for habit: Habit, on date: Date = Date()) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        
        let calendar = Calendar.current
        
        if habit.isCompletedOn(date: date) {
            // Remove completion for this date
            habits[index].completedDates.removeAll { completedDate in
                calendar.isDate(completedDate, inSameDayAs: date)
            }
        } else {
            // Add completion for this date
            habits[index].completedDates.append(date)
        }
    }
    
    // MARK: - Statistics
    
    /// Total completions across all habits
    var totalCompletions: Int {
        habits.reduce(0) { $0 + $1.totalCompletions }
    }
    
    /// Average completion rate across all habits
    var averageCompletionRate: Double {
        guard !habits.isEmpty else { return 0 }
        let total = habits.reduce(0.0) { $0 + $1.completionRate }
        return total / Double(habits.count)
    }
    
    /// Best current streak across all habits
    var bestCurrentStreak: Int {
        habits.map { $0.currentStreak }.max() ?? 0
    }
    
    /// Habits completed today
    var habitsCompletedToday: Int {
        habits.filter { $0.isCompletedToday }.count
    }
    
    /// Today's completion percentage
    var todayCompletionPercentage: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(habitsCompletedToday) / Double(habits.count) * 100
    }
    
    // MARK: - Reset
    
    /// Reset all data
    func resetAllData() {
        habits = []
        isPremium = false
        UserDefaults.standard.removeObject(forKey: habitsKey)
        UserDefaults.standard.removeObject(forKey: premiumKey)
    }
}
