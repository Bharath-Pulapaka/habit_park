//
//  MainTabView.swift
//  HabitSpark
//
//  Root view that handles onboarding and main app navigation
//

import SwiftUI

struct MainTabView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var store = HabitStore()
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                HabitListView()
                    .environmentObject(store)
                    .transition(.opacity)
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: hasCompletedOnboarding)
    }
}

// MARK: - Preview

#Preview {
    MainTabView()
        .preferredColorScheme(.dark)
}
