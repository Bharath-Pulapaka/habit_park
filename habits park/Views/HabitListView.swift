//
//  HabitListView.swift
//  HabitSpark
//
//  Main home screen showing all habits
//

import SwiftUI

struct HabitListView: View {
    @StateObject private var store = HabitStore()
    @State private var showingAddHabit = false
    @State private var showingSettings = false
    @State private var animatedItems: Set<UUID> = []
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.paddingLarge) {
                        // Header section
                        headerSection
                        
                        // Today's progress card
                        progressCard
                        
                        // Quick stats
                        if !store.habits.isEmpty {
                            quickStats
                        }
                        
                        // Habits section
                        habitsSection
                        
                        // Upgrade banner (for free users)
                        if !store.isPremium && store.habits.count >= 2 {
                            upgradeBanner
                        }
                    }
                    .padding(.horizontal, Theme.paddingMedium)
                    .padding(.bottom, 100)
                }
                
                // Floating add button
                VStack {
                    Spacer()
                    addButton
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView(store: store)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView(store: store)
            }
        }
        .onAppear {
            animateItems()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                
                Text("HabitSpark 🔥")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.textPrimary)
            }
            
            Spacer()
            
            Button {
                HapticFeedback.light()
                showingSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 44, height: 44)
                    .background(Theme.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.top, Theme.paddingMedium)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    // MARK: - Progress Card
    
    private var progressCard: some View {
        VStack(spacing: Theme.paddingMedium) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Progress")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(Date().formatted(as: "EEEE, MMM d"))
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 6)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: store.habits.isEmpty ? 0 : CGFloat(store.todayCompletionPercentage / 100))
                        .stroke(
                            Theme.primaryGradient,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(), value: store.todayCompletionPercentage)
                    
                    Text("\(Int(store.todayCompletionPercentage))%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                }
            }
            
            // Progress message
            HStack(spacing: Theme.paddingSmall) {
                Image(systemName: progressIcon)
                    .foregroundColor(.orange)
                
                Text(progressMessage)
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                
                Spacer()
            }
        }
        .cardStyle()
    }
    
    private var progressIcon: String {
        let percentage = store.todayCompletionPercentage
        if percentage == 100 { return "star.fill" }
        if percentage >= 75 { return "flame.fill" }
        if percentage >= 50 { return "bolt.fill" }
        if percentage > 0 { return "leaf.fill" }
        return "sunrise.fill"
    }
    
    private var progressMessage: String {
        let remaining = store.habits.count - store.habitsCompletedToday
        let percentage = store.todayCompletionPercentage
        
        if store.habits.isEmpty {
            return "Add your first habit to get started!"
        } else if percentage == 100 {
            return "Amazing! You've completed all habits! 🎉"
        } else if percentage >= 75 {
            return "Almost there! \(remaining) habit\(remaining == 1 ? "" : "s") left!"
        } else if percentage >= 50 {
            return "Great progress! Keep going! 💪"
        } else if percentage > 0 {
            return "Good start! \(remaining) more to go!"
        } else {
            return "Let's make today count! 🚀"
        }
    }
    
    // MARK: - Quick Stats
    
    private var quickStats: some View {
        HStack(spacing: Theme.paddingMedium) {
            StatCard(
                icon: "flame.fill",
                value: "\(store.bestCurrentStreak)",
                label: "Best Streak",
                color: .orange
            )
            
            StatCard(
                icon: "checkmark.circle.fill",
                value: "\(store.totalCompletions)",
                label: "Total Done",
                color: .green
            )
            
            StatCard(
                icon: "chart.line.uptrend.xyaxis",
                value: store.averageCompletionRate.percentageString,
                label: "Avg Rate",
                color: .blue
            )
        }
    }
    
    // MARK: - Habits Section
    
    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            HStack {
                Text("Your Habits")
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                if !store.habits.isEmpty {
                    Text("\(store.habitsCompletedToday)/\(store.habits.count) done")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.cardBackground)
                        .cornerRadius(12)
                }
            }
            
            if store.habits.isEmpty {
                emptyStateView
            } else {
                ForEach(store.habits) { habit in
                    NavigationLink(destination: HabitDetailView(habit: habit, store: store)) {
                        HabitCard(habit: habit, store: store)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .opacity(animatedItems.contains(habit.id) ? 1 : 0)
                    .offset(y: animatedItems.contains(habit.id) ? 0 : 20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(store.habits.firstIndex(where: { $0.id == habit.id }) ?? 0) * 0.1), value: animatedItems.contains(habit.id))
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: Theme.paddingMedium) {
            Image(systemName: "sparkles")
                .font(.system(size: 50))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange, .yellow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("No habits yet")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textPrimary)
            
            Text("Start building positive habits today!\nTap the + button to add your first habit.")
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.paddingXLarge)
        .cardStyle()
    }
    
    // MARK: - Upgrade Banner
    
    private var upgradeBanner: some View {
        HStack(spacing: Theme.paddingMedium) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                    Text("Go Premium")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                }
                
                Text("Unlock unlimited habits, statistics & themes")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Button {
                HapticFeedback.medium()
                showingSettings = true
            } label: {
                Text("Upgrade")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
            }
        }
        .padding(Theme.paddingMedium)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.orange.opacity(0.2),
                            Color.yellow.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button {
            HapticFeedback.medium()
            if store.canAddHabit {
                showingAddHabit = true
            } else {
                showingSettings = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                if !store.canAddHabit {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                }
            }
            .foregroundColor(.white)
            .frame(width: store.canAddHabit ? 60 : 80, height: 60)
            .background(
                Group {
                    if store.canAddHabit {
                        Theme.primaryGradient
                    } else {
                        LinearGradient(
                            colors: [.gray, .gray.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .clipShape(Capsule())
            .shadow(color: store.canAddHabit ? Color.orange.opacity(0.4) : Color.gray.opacity(0.3), radius: 10, x: 0, y: 5)
        }
        .padding(.bottom, Theme.paddingLarge)
    }
    
    // MARK: - Helpers
    
    private func animateItems() {
        for (index, habit) in store.habits.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                withAnimation {
                    _ = animatedItems.insert(habit.id)
                }
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Theme.textPrimary)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.paddingMedium)
        .cardStyle()
    }
}

// MARK: - Preview

#Preview {
    HabitListView()
}
