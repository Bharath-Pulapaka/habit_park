//
//  SettingsView.swift
//  HabitSpark
//
//  Settings and premium upgrade screen
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var showResetAlert = false
    @State private var showPremiumInfo = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.paddingLarge) {
                        // Premium section
                        premiumSection
                        
                        // Account section
                        accountSection
                        
                        // Statistics section
                        if !store.habits.isEmpty {
                            statisticsSection
                        }
                        
                        // About section
                        aboutSection
                        
                        // App info
                        appInfo
                    }
                    .padding(Theme.paddingMedium)
                    .padding(.bottom, Theme.paddingXLarge)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.clear, for: .navigationBar)
            .alert("Reset All Data", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    store.resetAllData()
                    HapticFeedback.error()
                }
            } message: {
                Text("This will delete all your habits and progress. This action cannot be undone.")
            }
            .sheet(isPresented: $showPremiumInfo) {
                PremiumInfoView(store: store)
            }
        }
    }
    
    // MARK: - Premium Section
    
    private var premiumSection: some View {
        VStack(spacing: Theme.paddingMedium) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(store.isPremium ? "Premium Active" : "Free Plan")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                        
                        if store.isPremium {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    if store.isPremium {
                        Text("All features unlocked")
                            .font(.caption)
                            .foregroundColor(.green)
                    } else {
                        Text("\(store.remainingFreeSlots) of 3 free habits remaining")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                
                Spacer()
                
                if !store.isPremium {
                    Button {
                        showPremiumInfo = true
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
            }
            
            if !store.isPremium {
                // Feature comparison
                VStack(alignment: .leading, spacing: 8) {
                    FeatureRow(icon: "infinity", text: "Unlimited habits", isAvailable: false)
                    FeatureRow(icon: "chart.bar.fill", text: "Advanced statistics", isAvailable: false)
                    FeatureRow(icon: "paintpalette.fill", text: "Custom themes", isAvailable: false)
                    FeatureRow(icon: "bell.fill", text: "Smart reminders", isAvailable: false)
                }
                .padding(.top, 8)
            }
            
            // Demo toggle for testing
            Button {
                HapticFeedback.medium()
                withAnimation {
                    store.togglePremium()
                }
            } label: {
                Text(store.isPremium ? "Revert to Free (Demo)" : "Activate Premium (Demo)")
                    .font(.caption)
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.top, 4)
        }
        .cardStyle()
    }
    
    // MARK: - Account Section
    
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            Text("Account")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: 0) {
                SettingsRow(
                    icon: "person.circle.fill",
                    title: "Profile",
                    subtitle: "Manage your account",
                    color: .blue
                ) {
                    // Profile action
                }
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                SettingsRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: store.isPremium ? "Customize alerts" : "Premium feature",
                    color: .purple,
                    isLocked: !store.isPremium
                ) {
                    if !store.isPremium {
                        showPremiumInfo = true
                    }
                }
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                SettingsRow(
                    icon: "cloud.fill",
                    title: "Backup & Sync",
                    subtitle: "Coming soon",
                    color: .cyan,
                    isDisabled: true
                ) {
                    // Backup action
                }
            }
            .cardStyle()
        }
    }
    
    // MARK: - Statistics Section
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            Text("Your Stats")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: Theme.paddingMedium) {
                MiniStatCard(
                    icon: "list.bullet",
                    value: "\(store.habits.count)",
                    label: "Total Habits",
                    color: .blue
                )
                
                MiniStatCard(
                    icon: "checkmark.circle.fill",
                    value: "\(store.totalCompletions)",
                    label: "Completions",
                    color: .green
                )
                
                MiniStatCard(
                    icon: "flame.fill",
                    value: "\(store.bestCurrentStreak)",
                    label: "Best Streak",
                    color: .orange
                )
                
                MiniStatCard(
                    icon: "chart.line.uptrend.xyaxis",
                    value: store.averageCompletionRate.percentageString,
                    label: "Success Rate",
                    color: .purple
                )
            }
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: Theme.paddingMedium) {
            Text("About")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: 0) {
                SettingsRow(
                    icon: "star.fill",
                    title: "Rate App",
                    subtitle: "Love HabitSpark? Rate us!",
                    color: .yellow
                ) {
                    // Rate action
                }
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                SettingsRow(
                    icon: "envelope.fill",
                    title: "Contact Us",
                    subtitle: "Feedback & support",
                    color: .green
                ) {
                    // Contact action
                }
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                SettingsRow(
                    icon: "doc.text.fill",
                    title: "Privacy Policy",
                    subtitle: "How we handle your data",
                    color: .gray
                ) {
                    // Privacy action
                }
            }
            .cardStyle()
        }
    }
    
    // MARK: - App Info
    
    private var appInfo: some View {
        VStack(spacing: Theme.paddingMedium) {
            Text("🔥")
                .font(.system(size: 40))
            
            Text("HabitSpark")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            Text("Version 1.0.0")
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            
            Button {
                HapticFeedback.error()
                showResetAlert = true
            } label: {
                Text("Reset All Data")
                    .font(.caption)
                    .foregroundColor(.red.opacity(0.8))
            }
            .padding(.top, Theme.paddingSmall)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.paddingLarge)
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var isLocked: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(title)
                            .font(.subheadline)
                            .foregroundColor(isDisabled ? Theme.textTertiary : Theme.textPrimary)
                        
                        if isLocked {
                            Image(systemName: "lock.fill")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(Theme.textTertiary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
        }
        .disabled(isDisabled)
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let text: String
    let isAvailable: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isAvailable ? "checkmark.circle.fill" : icon)
                .font(.caption)
                .foregroundColor(isAvailable ? .green : .orange)
            
            Text(text)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            
            Spacer()
            
            if !isAvailable {
                Text("Premium")
                    .font(.caption2)
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(4)
            }
        }
    }
}

// MARK: - Mini Stat Card

struct MiniStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Text(label)
                    .font(.caption2)
                    .foregroundColor(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadiusMedium)
    }
}

// MARK: - Premium Info View

struct PremiumInfoView: View {
    @ObservedObject var store: HabitStore
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.paddingLarge) {
                        // Header
                        VStack(spacing: Theme.paddingMedium) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Go Premium")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(Theme.textPrimary)
                            
                            Text("Unlock your full potential")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding(.top, Theme.paddingXLarge)
                        
                        // Features
                        VStack(spacing: Theme.paddingMedium) {
                            PremiumFeatureCard(
                                icon: "infinity",
                                title: "Unlimited Habits",
                                description: "Track as many habits as you want",
                                color: .blue
                            )
                            
                            PremiumFeatureCard(
                                icon: "chart.bar.fill",
                                title: "Advanced Statistics",
                                description: "Deep insights into your progress",
                                color: .green
                            )
                            
                            PremiumFeatureCard(
                                icon: "paintpalette.fill",
                                title: "Custom Themes",
                                description: "Personalize your experience",
                                color: .purple
                            )
                            
                            PremiumFeatureCard(
                                icon: "bell.badge.fill",
                                title: "Smart Reminders",
                                description: "Never miss completing a habit",
                                color: .orange
                            )
                            
                            PremiumFeatureCard(
                                icon: "icloud.fill",
                                title: "Cloud Backup",
                                description: "Sync across all your devices",
                                color: .cyan
                            )
                        }
                        
                        // Pricing
                        VStack(spacing: Theme.paddingMedium) {
                            Text("Choose Your Plan")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                            
                            // Monthly
                            PricingCard(
                                title: "Monthly",
                                price: "$4.99",
                                period: "/month",
                                isPopular: false
                            ) {
                                activatePremium()
                            }
                            
                            // Yearly
                            PricingCard(
                                title: "Yearly",
                                price: "$29.99",
                                period: "/year",
                                isPopular: true,
                                savings: "Save 50%"
                            ) {
                                activatePremium()
                            }
                        }
                        .padding(.top, Theme.paddingMedium)
                        
                        // Disclaimer
                        Text("Payment will be charged to your Apple ID account. Subscription automatically renews unless cancelled.")
                            .font(.caption2)
                            .foregroundColor(Theme.textTertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        // Restore
                        Button {
                            // Restore purchases
                        } label: {
                            Text("Restore Purchases")
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding(.bottom, Theme.paddingXLarge)
                    }
                    .padding(Theme.paddingMedium)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
        }
    }
    
    private func activatePremium() {
        HapticFeedback.success()
        store.togglePremium()
        dismiss()
    }
}

// MARK: - Premium Feature Card

struct PremiumFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Theme.paddingMedium) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.2))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadiusMedium)
    }
}

// MARK: - Pricing Card

struct PricingCard: View {
    let title: String
    let price: String
    let period: String
    var isPopular: Bool = false
    var savings: String? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if isPopular {
                    Text("MOST POPULAR")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.yellow)
                        .cornerRadius(20)
                }
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text(price)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(period)
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                
                if let savings = savings {
                    Text(savings)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .fill(isPopular ? Color.orange.opacity(0.2) : Theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusLarge)
                    .stroke(isPopular ? Color.orange : Color.white.opacity(0.1), lineWidth: isPopular ? 2 : 1)
            )
        }
    }
}

// MARK: - Preview

#Preview {
    SettingsView(store: HabitStore())
}
