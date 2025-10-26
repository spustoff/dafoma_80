//
//  Achievement.swift
//  TimeTrail
//

import Foundation

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let iconName: String
    let requirement: Int
    var isUnlocked: Bool
    var progress: Int
    let category: AchievementCategory
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        iconName: String,
        requirement: Int,
        isUnlocked: Bool = false,
        progress: Int = 0,
        category: AchievementCategory,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.iconName = iconName
        self.requirement = requirement
        self.isUnlocked = isUnlocked
        self.progress = progress
        self.category = category
        self.createdAt = createdAt
    }
    
    var progressPercentage: Double {
        min(Double(progress) / Double(requirement), 1.0)
    }
}

enum AchievementCategory: String, Codable, CaseIterable {
    case challenges = "Challenges"
    case streaks = "Streaks"
    case points = "Points"
    case mastery = "Mastery"
}

