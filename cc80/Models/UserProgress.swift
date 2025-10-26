//
//  UserProgress.swift
//  TimeTrail
//

import Foundation

struct UserProgress: Codable {
    var totalPoints: Int
    var completedChallenges: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastCompletionDate: Date?
    var level: Int
    var experiencePoints: Int
    var categoryStats: [String: CategoryStats]
    
    init(
        totalPoints: Int = 0,
        completedChallenges: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastCompletionDate: Date? = nil,
        level: Int = 1,
        experiencePoints: Int = 0,
        categoryStats: [String: CategoryStats] = [:]
    ) {
        self.totalPoints = totalPoints
        self.completedChallenges = completedChallenges
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastCompletionDate = lastCompletionDate
        self.level = level
        self.experiencePoints = experiencePoints
        self.categoryStats = categoryStats
    }
    
    var nextLevelXP: Int {
        level * 1000
    }
    
    var levelProgress: Double {
        Double(experiencePoints) / Double(nextLevelXP)
    }
    
    mutating func updateStreak() {
        guard let lastDate = lastCompletionDate else {
            currentStreak = 1
            longestStreak = max(longestStreak, currentStreak)
            return
        }
        
        let calendar = Calendar.current
        let daysSinceLastCompletion = calendar.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        
        if daysSinceLastCompletion == 0 {
            // Same day, streak continues
            return
        } else if daysSinceLastCompletion == 1 {
            // Next day, increment streak
            currentStreak += 1
            longestStreak = max(longestStreak, currentStreak)
        } else {
            // Streak broken
            currentStreak = 1
        }
    }
}

struct CategoryStats: Codable {
    var completedCount: Int
    var totalPoints: Int
    
    init(completedCount: Int = 0, totalPoints: Int = 0) {
        self.completedCount = completedCount
        self.totalPoints = totalPoints
    }
}

