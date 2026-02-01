//
//  OnboardingView.swift
//  HabitSpark
//
//  First-time user onboarding experience
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "sparkles",
            title: "Welcome to HabitSpark",
            description: "Build lasting habits with a simple, beautiful, and motivating experience.",
            color: .orange
        ),
        OnboardingPage(
            icon: "checkmark.circle.fill",
            title: "Track Daily Progress",
            description: "Complete habits each day and watch your progress grow. Simple taps, powerful results.",
            color: .green
        ),
        OnboardingPage(
            icon: "flame.fill",
            title: "Build Streaks",
            description: "Stay motivated with streak tracking. Don't break the chain!",
            color: .red
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "See Your Growth",
            description: "Visualize your journey with beautiful statistics and calendar views.",
            color: .blue
        )
    ]
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                    .padding()
                }
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        pageView(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Navigation
                VStack(spacing: Theme.paddingLarge) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(currentPage == index ? Color.orange : Color.white.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(currentPage == index ? 1.2 : 1.0)
                                .animation(.spring(), value: currentPage)
                        }
                    }
                    
                    // Action button
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation(.spring()) {
                                currentPage += 1
                            }
                        } else {
                            completeOnboarding()
                        }
                    } label: {
                        HStack {
                            Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                            Image(systemName: currentPage < pages.count - 1 ? "arrow.right" : "sparkles")
                        }
                        .primaryButtonStyle()
                    }
                    .padding(.horizontal, Theme.paddingLarge)
                }
                .padding(.bottom, Theme.paddingXLarge)
            }
        }
    }
    
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: Theme.paddingXLarge) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 150, height: 150)
                
                Circle()
                    .fill(page.color.opacity(0.1))
                    .frame(width: 180, height: 180)
                
                Image(systemName: page.icon)
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [page.color, page.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Text
            VStack(spacing: Theme.paddingMedium) {
                Text(page.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.paddingLarge)
            }
            
            Spacer()
            Spacer()
        }
    }
    
    private func completeOnboarding() {
        HapticFeedback.success()
        withAnimation(.spring()) {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

// MARK: - Preview

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
