//
//  Extensions.swift
//  HabitSpark
//
//  Utility extensions for the app
//

import SwiftUI

// MARK: - Date Extensions

extension Date {
    /// Get start of day
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// Get formatted string
    func formatted(as format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
    
    /// Get relative date string (Today, Yesterday, etc.)
    var relativeString: String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(self) {
            return "Today"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: self)
        }
    }
    
    /// Get day name (Mon, Tue, etc.)
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: self)
    }
    
    /// Get day number
    var dayNumber: Int {
        Calendar.current.component(.day, from: self)
    }
    
    /// Get last N days
    static func lastDays(_ count: Int) -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        
        return (0..<count).compactMap { days in
            calendar.date(byAdding: .day, value: -days, to: today)
        }.reversed()
    }
    
    /// Check if date is in current week
    var isInCurrentWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// Check if date is in current month
    var isInCurrentMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
}

// MARK: - String Extensions

extension String {
    /// Capitalize first letter only
    var capitalizedFirst: String {
        prefix(1).uppercased() + dropFirst()
    }
    
    /// Check if string is valid (not empty after trimming)
    var isValidInput: Bool {
        !trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Double Extensions

extension Double {
    /// Format as percentage string
    var percentageString: String {
        String(format: "%.0f%%", self)
    }
    
    /// Format as clean decimal string
    var cleanString: String {
        self.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", self)
            : String(format: "%.1f", self)
    }
}

// MARK: - Animation Extensions

extension Animation {
    /// Spring animation for interactions
    static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0)
    
    /// Smooth easing animation
    static let smooth = Animation.easeInOut(duration: 0.3)
    
    /// Quick response animation
    static let quick = Animation.easeOut(duration: 0.15)
}

// MARK: - View Transitions

extension AnyTransition {
    /// Slide and fade transition
    static var slideAndFade: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }
    
    /// Scale and fade transition
    static var scaleAndFade: AnyTransition {
        .scale(scale: 0.9).combined(with: .opacity)
    }
}

// MARK: - Haptic Feedback

struct HapticFeedback {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}
