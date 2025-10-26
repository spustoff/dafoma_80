//
//  StorageService.swift
//  TimeTrail
//

import Foundation

class StorageService {
    static let shared = StorageService()
    
    private let challengesKey = "timetrail_challenges"
    private let achievementsKey = "timetrail_achievements"
    private let progressKey = "timetrail_progress"
    
    private init() {}
    
    // MARK: - Challenges
    
    func saveChallenges(_ challenges: [Challenge]) {
        if let encoded = try? JSONEncoder().encode(challenges) {
            UserDefaults.standard.set(encoded, forKey: challengesKey)
        }
    }
    
    func loadChallenges() -> [Challenge] {
        guard let data = UserDefaults.standard.data(forKey: challengesKey),
              let challenges = try? JSONDecoder().decode([Challenge].self, from: data) else {
            return generateInitialChallenges()
        }
        return challenges
    }
    
    // MARK: - Achievements
    
    func saveAchievements(_ achievements: [Achievement]) {
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementsKey)
        }
    }
    
    func loadAchievements() -> [Achievement] {
        guard let data = UserDefaults.standard.data(forKey: achievementsKey),
              let achievements = try? JSONDecoder().decode([Achievement].self, from: data) else {
            return generateInitialAchievements()
        }
        return achievements
    }
    
    // MARK: - User Progress
    
    func saveProgress(_ progress: UserProgress) {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
    
    func loadProgress() -> UserProgress {
        guard let data = UserDefaults.standard.data(forKey: progressKey),
              let progress = try? JSONDecoder().decode(UserProgress.self, from: data) else {
            return UserProgress()
        }
        return progress
    }
    
    // MARK: - Reset
    
    func resetAllData() {
        UserDefaults.standard.removeObject(forKey: challengesKey)
        UserDefaults.standard.removeObject(forKey: achievementsKey)
        UserDefaults.standard.removeObject(forKey: progressKey)
    }
    
    // MARK: - Initial Data Generation
    
    private func generateInitialChallenges() -> [Challenge] {
        return [
            Challenge(
                title: "Morning Energy Boost",
                description: "Complete 5 minutes of stretching or light exercise",
                category: .fitness,
                duration: 300,
                difficulty: .easy,
                points: 50
            ),
            Challenge(
                title: "Focused Work Session",
                description: "Work on a task with full focus for 25 minutes",
                category: .productivity,
                duration: 1500,
                difficulty: .medium,
                points: 100
            ),
            Challenge(
                title: "Mindful Breathing",
                description: "Practice deep breathing for 3 minutes",
                category: .mindfulness,
                duration: 180,
                difficulty: .easy,
                points: 50
            ),
            Challenge(
                title: "Creative Burst",
                description: "Spend 10 minutes on a creative project",
                category: .creativity,
                duration: 600,
                difficulty: .easy,
                points: 75
            ),
            Challenge(
                title: "Power Learning",
                description: "Learn something new for 15 minutes",
                category: .learning,
                duration: 900,
                difficulty: .medium,
                points: 100
            ),
            Challenge(
                title: "Connect & Share",
                description: "Reach out to a friend or family member for 5 minutes",
                category: .social,
                duration: 300,
                difficulty: .easy,
                points: 50
            ),
            Challenge(
                title: "Fitness Challenge",
                description: "Complete a 30-minute workout session",
                category: .fitness,
                duration: 1800,
                difficulty: .hard,
                points: 150
            ),
            Challenge(
                title: "Deep Work",
                description: "Complete 50 minutes of uninterrupted work",
                category: .productivity,
                duration: 3000,
                difficulty: .hard,
                points: 200
            ),
            Challenge(
                title: "Meditation Master",
                description: "Meditate for 10 minutes",
                category: .mindfulness,
                duration: 600,
                difficulty: .medium,
                points: 100
            ),
            Challenge(
                title: "Artistic Expression",
                description: "Create art or write for 20 minutes",
                category: .creativity,
                duration: 1200,
                difficulty: .medium,
                points: 120
            )
        ]
    }
    
    private func generateInitialAchievements() -> [Achievement] {
        return [
            Achievement(
                title: "First Steps",
                description: "Complete your first challenge",
                iconName: "flag.fill",
                requirement: 1,
                category: .challenges
            ),
            Achievement(
                title: "Getting Started",
                description: "Complete 5 challenges",
                iconName: "star.fill",
                requirement: 5,
                category: .challenges
            ),
            Achievement(
                title: "Challenge Master",
                description: "Complete 25 challenges",
                iconName: "crown.fill",
                requirement: 25,
                category: .challenges
            ),
            Achievement(
                title: "Unstoppable",
                description: "Complete 50 challenges",
                iconName: "bolt.fill",
                requirement: 50,
                category: .challenges
            ),
            Achievement(
                title: "Streak Starter",
                description: "Maintain a 3-day streak",
                iconName: "flame.fill",
                requirement: 3,
                category: .streaks
            ),
            Achievement(
                title: "On Fire",
                description: "Maintain a 7-day streak",
                iconName: "flame.circle.fill",
                requirement: 7,
                category: .streaks
            ),
            Achievement(
                title: "Dedication",
                description: "Maintain a 30-day streak",
                iconName: "calendar.circle.fill",
                requirement: 30,
                category: .streaks
            ),
            Achievement(
                title: "Point Collector",
                description: "Earn 500 points",
                iconName: "dollarsign.circle.fill",
                requirement: 500,
                category: .points
            ),
            Achievement(
                title: "Point Master",
                description: "Earn 2000 points",
                iconName: "sparkles",
                requirement: 2000,
                category: .points
            ),
            Achievement(
                title: "Fitness Guru",
                description: "Complete 10 fitness challenges",
                iconName: "figure.run",
                requirement: 10,
                category: .mastery
            )
        ]
    }
}

