//
//  ChallengesView.swift
//  TimeTrail
//

import SwiftUI

struct ChallengesView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var challengeService: ChallengeService
    let accentColor: Color
    
    @State private var selectedCategory: ChallengeCategory? = nil
    
    var filteredChallenges: [Challenge] {
        if let category = selectedCategory {
            return challengeService.dailyChallenges.filter { $0.category == category }
        }
        return challengeService.dailyChallenges
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Stats
                HStack(spacing: 16) {
                    StatCard(
                        icon: "flame.fill",
                        value: "\(viewModel.userProgress.currentStreak)",
                        label: "Day Streak",
                        accentColor: accentColor
                    )
                    
                    StatCard(
                        icon: "checkmark.circle.fill",
                        value: "\(viewModel.userProgress.completedChallenges)",
                        label: "Completed",
                        accentColor: accentColor
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Level Progress
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Level \(viewModel.userProgress.level)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.black)
                        Spacer()
                        Text("\(viewModel.userProgress.experiencePoints) / \(viewModel.userProgress.nextLevelXP) XP")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 8)
                            
                            Capsule()
                                .fill(accentColor)
                                .frame(width: geometry.size.width * CGFloat(viewModel.userProgress.levelProgress), height: 8)
                        }
                    }
                    .frame(height: 8)
                }
                .padding(.horizontal, 20)
                
                // Category Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterChip(
                            title: "All",
                            isSelected: selectedCategory == nil,
                            accentColor: accentColor
                        ) {
                            selectedCategory = nil
                        }
                        
                        ForEach(ChallengeCategory.allCases, id: \.self) { category in
                            CategoryFilterChip(
                                title: category.rawValue,
                                icon: category.iconName,
                                isSelected: selectedCategory == category,
                                accentColor: accentColor
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 8)
                
                // Challenges List
                VStack(spacing: 16) {
                    ForEach(filteredChallenges) { challenge in
                        ChallengeCard(
                            challenge: challenge,
                            accentColor: accentColor,
                            onStart: {
                                challengeService.startChallenge(challenge)
                            },
                            onComplete: {
                                challengeService.completeChallenge(challenge, viewModel: viewModel)
                            },
                            onCancel: {
                                challengeService.cancelChallenge(challenge)
                            }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(accentColor)
                .frame(width: 40, height: 40)
                .background(accentColor.opacity(0.15))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct CategoryFilterChip: View {
    let title: String
    var icon: String? = nil
    let isSelected: Bool
    let accentColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                }
                Text(title)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : accentColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? accentColor : accentColor.opacity(0.15))
            .cornerRadius(20)
        }
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    let accentColor: Color
    let onStart: () -> Void
    let onComplete: () -> Void
    let onCancel: () -> Void
    
    @State private var remainingTime: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: challenge.category.iconName)
                    .font(.system(size: 20))
                    .foregroundColor(accentColor)
                    .frame(width: 40, height: 40)
                    .background(accentColor.opacity(0.15))
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(challenge.category.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if challenge.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.green)
                }
            }
            
            Text(challenge.description)
                .font(.system(size: 15))
                .foregroundColor(.gray)
                .lineSpacing(4)
            
            // Stats
            HStack(spacing: 16) {
                Label(formatDuration(challenge.duration), systemImage: "clock")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(accentColor)
                
                Label(challenge.difficulty.rawValue, systemImage: "chart.bar")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(accentColor)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                    Text("\(challenge.points)")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(accentColor)
            }
            
            // Timer (if active)
            if challenge.isActive {
                VStack(spacing: 8) {
                    HStack {
                        Text("Time Remaining")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                        Spacer()
                        Text(formatTimeRemaining(remainingTime))
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(accentColor)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 6)
                            
                            Capsule()
                                .fill(remainingTime > 60 ? accentColor : Color.red)
                                .frame(width: geometry.size.width * CGFloat(remainingTime / challenge.duration), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
                .onAppear {
                    remainingTime = challenge.remainingTime
                    startTimer()
                }
                .onDisappear {
                    stopTimer()
                }
                .onChange(of: challenge.isActive) { isActive in
                    if isActive {
                        remainingTime = challenge.remainingTime
                        startTimer()
                    } else {
                        stopTimer()
                    }
                }
            }
            
            // Action Button
            if !challenge.isCompleted {
                Button(action: {
                    if challenge.isActive {
                        if remainingTime > 0 {
                            onComplete()
                        }
                    } else {
                        onStart()
                    }
                }) {
                    Text(challenge.isActive ? "Complete Challenge" : "Start Challenge")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(challenge.isActive ? Color.green : accentColor)
                        .cornerRadius(12)
                }
                
                if challenge.isActive {
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            } else {
                // Completed - show retry button
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Completed")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.green)
                        Spacer()
                        Text("+\(challenge.points) pts")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(accentColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                    
                    Button(action: onStart) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Retry Challenge")
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(accentColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(accentColor.opacity(0.15))
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
    
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
            } else {
                stopTimer()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        if minutes < 60 {
            return "\(minutes)m"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            return remainingMinutes > 0 ? "\(hours)h \(remainingMinutes)m" : "\(hours)h"
        }
    }
    
    private func formatTimeRemaining(_ seconds: TimeInterval) -> String {
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

