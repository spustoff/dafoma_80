//
//  MainGameView.swift
//  TimeTrail
//

import SwiftUI

struct MainGameView: View {
    @StateObject private var viewModel = GameViewModel()
    @StateObject private var challengeService = ChallengeService.shared
    @State private var selectedTab = 0
    
    let accentColor = Color(hex: "9C836A")
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Navigation Bar
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TimeTrail")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Level \(viewModel.userProgress.level)")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(accentColor)
                        }
                        
                        Spacer()
                        
                        // Points display
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 14))
                                .foregroundColor(accentColor)
                            Text("\(viewModel.userProgress.totalPoints)")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.black)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(accentColor.opacity(0.15))
                        .cornerRadius(20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 8)
                    
                    // Tab Content
                    TabView(selection: $selectedTab) {
                        ChallengesView(viewModel: viewModel, challengeService: challengeService, accentColor: accentColor)
                            .tag(0)
                        
                        ProgressView(viewModel: viewModel, accentColor: accentColor)
                            .tag(1)
                        
                        SettingsView(viewModel: viewModel, accentColor: accentColor)
                            .tag(2)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    
                    // Custom Tab Bar
                    HStack(spacing: 0) {
                        TabBarButton(icon: "flag.fill", title: "Challenges", isSelected: selectedTab == 0, accentColor: accentColor) {
                            selectedTab = 0
                        }
                        
                        TabBarButton(icon: "chart.bar.fill", title: "Progress", isSelected: selectedTab == 1, accentColor: accentColor) {
                            selectedTab = 1
                        }
                        
                        TabBarButton(icon: "gearshape.fill", title: "Settings", isSelected: selectedTab == 2, accentColor: accentColor) {
                            selectedTab = 2
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 20)
                    .background(Color.white)
                }
                
                // Achievement Unlocked Overlay
                if let achievement = viewModel.showAchievementUnlocked {
                    AchievementUnlockedView(achievement: achievement, accentColor: accentColor) {
                        viewModel.dismissAchievementNotification()
                    }
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(1)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let accentColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? accentColor : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}

struct AchievementUnlockedView: View {
    let achievement: Achievement
    let accentColor: Color
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            VStack(spacing: 20) {
                Image(systemName: achievement.iconName)
                    .font(.system(size: 60))
                    .foregroundColor(accentColor)
                
                Text("Achievement Unlocked!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                
                Text(achievement.title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(accentColor)
                
                Text(achievement.description)
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                Button(action: onDismiss) {
                    Text("Awesome!")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(accentColor)
                        .cornerRadius(12)
                }
                .padding(.top, 10)
            }
            .padding(30)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(radius: 20)
            .padding(.horizontal, 40)
        }
    }
}

