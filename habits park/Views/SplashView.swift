//
//  SplashView.swift
//  HabitSpark
//
//  Animated splash screen
//

import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var showMainApp = false
    
    var body: some View {
        if showMainApp {
            MainTabView()
                .transition(.opacity)
        } else {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: Theme.paddingLarge) {
                    // Animated logo
                    ZStack {
                        // Outer glow
                        Circle()
                            .fill(Color.orange.opacity(0.1))
                            .frame(width: 180, height: 180)
                            .scaleEffect(isAnimating ? 1.2 : 1.0)
                        
                        // Middle ring
                        Circle()
                            .fill(Color.orange.opacity(0.2))
                            .frame(width: 140, height: 140)
                            .scaleEffect(isAnimating ? 1.1 : 1.0)
                        
                        // Inner circle with icon
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .shadow(color: .orange.opacity(0.5), radius: 20)
                        
                        // Fire icon
                        Image(systemName: "flame.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                            .scaleEffect(isAnimating ? 1.1 : 1.0)
                    }
                    .animation(
                        Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                        value: isAnimating
                    )
                    
                    // App name
                    VStack(spacing: 8) {
                        Text("HabitSpark")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Build Better Habits")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.5)) {
                    isAnimating = true
                }
                
                // Transition to main app after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showMainApp = true
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    SplashView()
        .preferredColorScheme(.dark)
}
