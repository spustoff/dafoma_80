//
//  GameViewModel.swift
//  TimeTrail
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var userProgress: UserProgress
    @Published var achievements: [Achievement]
    @Published var selectedChallenge: Challenge?
    @Published var showAchievementUnlocked: Achievement?
    
    private var timer: AnyCancellable?
    private let storageService = StorageService.shared
    
    init() {
        self.userProgress = storageService.loadProgress()
        self.achievements = storageService.loadAchievements()
    }
    
    func updateProgress(with challenge: Challenge) {
        // Update basic stats
        userProgress.totalPoints += challenge.points
        userProgress.completedChallenges += 1
        userProgress.experiencePoints += challenge.points
        
        // Update streak
        userProgress.updateStreak()
        userProgress.lastCompletionDate = Date()
        
        // Check for level up
        while userProgress.experiencePoints >= userProgress.nextLevelXP {
            userProgress.experiencePoints -= userProgress.nextLevelXP
            userProgress.level += 1
        }
        
        // Update category stats
        let categoryKey = challenge.category.rawValue
        var stats = userProgress.categoryStats[categoryKey] ?? CategoryStats()
        stats.completedCount += 1
        stats.totalPoints += challenge.points
        userProgress.categoryStats[categoryKey] = stats
        
        // Save progress
        storageService.saveProgress(userProgress)
        
        // Check and update achievements
        checkAchievements()
    }
    
    func checkAchievements() {
        var hasChanges = false
        
        for index in achievements.indices {
            if !achievements[index].isUnlocked {
                switch achievements[index].category {
                case .challenges:
                    achievements[index].progress = userProgress.completedChallenges
                case .streaks:
                    achievements[index].progress = userProgress.currentStreak
                case .points:
                    achievements[index].progress = userProgress.totalPoints
                case .mastery:
                    // For mastery achievements, check specific category completions
                    if achievements[index].title.contains("Fitness") {
                        achievements[index].progress = userProgress.categoryStats["Fitness"]?.completedCount ?? 0
                    }
                }
                
                if achievements[index].progress >= achievements[index].requirement {
                    achievements[index].isUnlocked = true
                    showAchievementUnlocked = achievements[index]
                    hasChanges = true
                }
            }
        }
        
        if hasChanges {
            storageService.saveAchievements(achievements)
        }
    }
    
    func resetProgress() {
        storageService.resetAllData()
        userProgress = storageService.loadProgress()
        achievements = storageService.loadAchievements()
        ChallengeService.shared.generateDailyChallenges()
    }
    
    func dismissAchievementNotification() {
        showAchievementUnlocked = nil
    }
}

