//
//  Theme.swift
//  HabitSpark
//
//  App-wide theming and color definitions
//

import SwiftUI

/// App-wide theme configuration
struct Theme {
    
    // MARK: - Brand Colors
    
    static let primary = Color("BrandPrimaryColor")
    static let secondary = Color("BrandSecondaryColor")
    static let accent = Color("AccentColor")
    
    // MARK: - Gradient Definitions
    
    static let primaryGradient = LinearGradient(
        colors: [Color.orange, Color.red],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.05, blue: 0.1),
            Color(red: 0.1, green: 0.08, blue: 0.15)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.1),
            Color.white.opacity(0.05)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Habit Colors
    
    static func color(for habitColor: HabitColor) -> Color {
        switch habitColor {
        case .orange: return Color.orange
        case .blue: return Color.blue
        case .green: return Color.green
        case .purple: return Color.purple
        case .pink: return Color.pink
        case .teal: return Color.teal
        case .red: return Color.red
        case .yellow: return Color.yellow
        }
    }
    
    static func gradient(for habitColor: HabitColor) -> LinearGradient {
        let baseColor = color(for: habitColor)
        return LinearGradient(
            colors: [baseColor, baseColor.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // MARK: - Text Colors
    
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.5)
    
    // MARK: - Background Colors
    
    static let cardBackground = Color.white.opacity(0.1)
    static let inputBackground = Color.white.opacity(0.08)
    
    // MARK: - Spacing
    
    static let paddingSmall: CGFloat = 8
    static let paddingMedium: CGFloat = 16
    static let paddingLarge: CGFloat = 24
    static let paddingXLarge: CGFloat = 32
    
    // MARK: - Corner Radius
    
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 16
    static let cornerRadiusXLarge: CGFloat = 24
    
    // MARK: - Shadows
    
    static let shadowRadius: CGFloat = 10
    static let shadowColor = Color.black.opacity(0.3)
}

// MARK: - View Extensions

extension View {
    /// Apply glass morphism effect
    func glassBackground() -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .fill(Theme.cardGradient)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                            .fill(Color.white.opacity(0.05))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
    
    /// Apply card style
    func cardStyle() -> some View {
        self
            .padding(Theme.paddingMedium)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .fill(Theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
    }
    
    /// Apply primary button style
    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Theme.primaryGradient)
            .cornerRadius(Theme.cornerRadiusMedium)
            .shadow(color: Color.orange.opacity(0.3), radius: 8, x: 0, y: 4)
    }
    
    /// Apply secondary button style
    func secondaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Theme.cardBackground)
            .cornerRadius(Theme.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusMedium)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
    }
}
