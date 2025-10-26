//
//  Challenge.swift
//  TimeTrail
//

import Foundation

struct Challenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let category: ChallengeCategory
    let duration: TimeInterval // in seconds
    let difficulty: Difficulty
    let points: Int
    var isCompleted: Bool
    var startTime: Date?
    var completionTime: Date?
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        category: ChallengeCategory,
        duration: TimeInterval,
        difficulty: Difficulty,
        points: Int,
        isCompleted: Bool = false,
        startTime: Date? = nil,
        completionTime: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.duration = duration
        self.difficulty = difficulty
        self.points = points
        self.isCompleted = isCompleted
        self.startTime = startTime
        self.completionTime = completionTime
        self.createdAt = createdAt
    }
    
    var remainingTime: TimeInterval {
        guard let start = startTime else { return duration }
        let elapsed = Date().timeIntervalSince(start)
        return max(0, duration - elapsed)
    }
    
    var isActive: Bool {
        startTime != nil && !isCompleted && remainingTime > 0
    }
}

enum ChallengeCategory: String, Codable, CaseIterable {
    case fitness = "Fitness"
    case productivity = "Productivity"
    case mindfulness = "Mindfulness"
    case creativity = "Creativity"
    case learning = "Learning"
    case social = "Social"
    
    var iconName: String {
        switch self {
        case .fitness: return "figure.walk"
        case .productivity: return "checkmark.circle"
        case .mindfulness: return "leaf"
        case .creativity: return "paintbrush"
        case .learning: return "book"
        case .social: return "person.2"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var multiplier: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        }
    }
}

