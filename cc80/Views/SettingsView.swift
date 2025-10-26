//
//  SettingsView.swift
//  TimeTrail
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: GameViewModel
    let accentColor: Color
    
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @State private var showResetAlert = false
    @State private var showMiniGame = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Manage your preferences")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                .padding(.top, 20)
                
                // Mini Game Section - Featured
                Button(action: {
                    showMiniGame = true
                }) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [accentColor, accentColor.opacity(0.7)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: "target")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("🎮 Mini Game")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Shoot targets and earn XP!")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(accentColor)
                    }
                    .padding(20)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                accentColor.opacity(0.1),
                                accentColor.opacity(0.05)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(accentColor.opacity(0.3), lineWidth: 2)
                    )
                    .shadow(color: accentColor.opacity(0.2), radius: 10, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
                
                // App Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("App")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 0) {
                        SettingsRow(
                            icon: "book.circle.fill",
                            title: "View Onboarding",
                            accentColor: accentColor,
                            action: {
                                hasCompletedOnboarding = false
                            }
                        )
                    }
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    .padding(.horizontal, 20)
                }
                
                // Danger Zone
                VStack(alignment: .leading, spacing: 12) {
                    Text("Danger Zone")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.red)
                        .padding(.horizontal, 20)
                    
                    Button(action: {
                        showResetAlert = true
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "trash.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.red)
                            
                            Text("Reset All Progress")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.red)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.red.opacity(0.5))
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)
                }
                
                // Version Info
                Text("TimeTrail v1.0.0")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                    .padding(.top, 20)
            }
            .padding(.bottom, 20)
        }
        .alert(isPresented: $showResetAlert) {
            Alert(
                title: Text("Reset All Progress"),
                message: Text("Are you sure you want to reset all your progress? This action cannot be undone."),
                primaryButton: .destructive(Text("Reset")) {
                    viewModel.resetProgress()
                },
                secondaryButton: .cancel()
            )
        }
        .fullScreenCover(isPresented: $showMiniGame) {
            MiniGameView(viewModel: viewModel, accentColor: accentColor)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let accentColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(accentColor)
                
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray.opacity(0.5))
            }
            .padding(16)
            .contentShape(Rectangle())
        }
    }
}

