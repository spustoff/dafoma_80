//
//  ProgressView.swift
//  TimeTrail
//

import SwiftUI

struct ProgressView: View {
    @ObservedObject var viewModel: GameViewModel
    let accentColor: Color
    
    @State private var selectedSegment = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Text("Your Progress")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Track your achievements and growth")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                .padding(.top, 20)
                
                // Segmented Control
                Picker("View", selection: $selectedSegment) {
                    Text("Stats").tag(0)
                    Text("Achievements").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                
                if selectedSegment == 0 {
                    statsView
                } else {
                    achievementsView
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    var statsView: some View {
        VStack(spacing: 20) {
            // Main Stats
            VStack(spacing: 16) {
                StatRow(
                    icon: "star.fill",
                    title: "Total Points",
                    value: "\(viewModel.userProgress.totalPoints)",
                    accentColor: accentColor
                )
                
                StatRow(
                    icon: "checkmark.circle.fill",
                    title: "Challenges Completed",
                    value: "\(viewModel.userProgress.completedChallenges)",
                    accentColor: accentColor
                )
                
                StatRow(
                    icon: "flame.fill",
                    title: "Current Streak",
                    value: "\(viewModel.userProgress.currentStreak) days",
                    accentColor: accentColor
                )
                
                StatRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Longest Streak",
                    value: "\(viewModel.userProgress.longestStreak) days",
                    accentColor: accentColor
                )
                
                StatRow(
                    icon: "arrow.up.circle.fill",
                    title: "Level",
                    value: "\(viewModel.userProgress.level)",
                    accentColor: accentColor
                )
            }
            .padding(.horizontal, 20)
            
            // Category Breakdown
            if !viewModel.userProgress.categoryStats.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Category Breakdown")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.userProgress.categoryStats.keys.sorted()), id: \.self) { key in
                            if let stats = viewModel.userProgress.categoryStats[key] {
                                CategoryStatCard(
                                    category: key,
                                    stats: stats,
                                    accentColor: accentColor
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    var achievementsView: some View {
        VStack(spacing: 16) {
            let unlockedCount = viewModel.achievements.filter { $0.isUnlocked }.count
            
            Text("\(unlockedCount) / \(viewModel.achievements.count) Unlocked")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(accentColor)
                .padding(.horizontal, 20)
            
            ForEach(viewModel.achievements) { achievement in
                AchievementCard(achievement: achievement, accentColor: accentColor)
            }
            .padding(.horizontal, 20)
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(accentColor)
                .frame(width: 48, height: 48)
                .background(accentColor.opacity(0.15))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct CategoryStatCard: View {
    let category: String
    let stats: CategoryStats
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                if let categoryEnum = ChallengeCategory.allCases.first(where: { $0.rawValue == category }) {
                    Image(systemName: categoryEnum.iconName)
                        .font(.system(size: 20))
                        .foregroundColor(accentColor)
                }
                
                Text(category)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
            }
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Completed")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                    Text("\(stats.completedCount)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Points")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                    Text("\(stats.totalPoints)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(accentColor)
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: achievement.iconName)
                .font(.system(size: 28))
                .foregroundColor(achievement.isUnlocked ? accentColor : .gray)
                .frame(width: 56, height: 56)
                .background((achievement.isUnlocked ? accentColor : Color.gray).opacity(0.15))
                .cornerRadius(14)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(achievement.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(achievement.isUnlocked ? .black : .gray)
                
                Text(achievement.description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                if !achievement.isUnlocked {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(achievement.progress) / \(achievement.requirement)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 4)
                                
                                Capsule()
                                    .fill(accentColor)
                                    .frame(width: geometry.size.width * CGFloat(achievement.progressPercentage), height: 4)
                            }
                        }
                        .frame(height: 4)
                    }
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                        Text("Unlocked")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.green)
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        .opacity(achievement.isUnlocked ? 1.0 : 0.7)
    }
}

