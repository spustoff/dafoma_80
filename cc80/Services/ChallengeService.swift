//
//  ChallengeService.swift
//  TimeTrail
//

import Foundation
import Combine

class ChallengeService: ObservableObject {
    static let shared = ChallengeService()
    
    @Published var dailyChallenges: [Challenge] = []
    private var timer: Timer?
    
    private init() {
        loadDailyChallenges()
        startDailyRefresh()
    }
    
    func loadDailyChallenges() {
        let allChallenges = StorageService.shared.loadChallenges()
        
        // Get today's date as key
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Check if we need to generate new daily challenges
        if let lastChallengeDate = allChallenges.first?.createdAt,
           calendar.isDate(lastChallengeDate, inSameDayAs: today),
           !allChallenges.isEmpty {
            dailyChallenges = allChallenges
        } else {
            generateDailyChallenges()
        }
    }
    
    func generateDailyChallenges() {
        dailyChallenges = StorageService.shared.loadChallenges()
        StorageService.shared.saveChallenges(dailyChallenges)
    }
    
    func startChallenge(_ challenge: Challenge) {
        if let index = dailyChallenges.firstIndex(where: { $0.id == challenge.id }) {
            dailyChallenges[index].startTime = Date()
            dailyChallenges[index].isCompleted = false
            dailyChallenges[index].completionTime = nil
            saveChallenges()
        }
    }
    
    func completeChallenge(_ challenge: Challenge, viewModel: GameViewModel) {
        if let index = dailyChallenges.firstIndex(where: { $0.id == challenge.id }) {
            dailyChallenges[index].isCompleted = true
            dailyChallenges[index].completionTime = Date()
            saveChallenges()
            
            // Update progress
            viewModel.updateProgress(with: challenge)
        }
    }
    
    func cancelChallenge(_ challenge: Challenge) {
        if let index = dailyChallenges.firstIndex(where: { $0.id == challenge.id }) {
            dailyChallenges[index].startTime = nil
            saveChallenges()
        }
    }
    
    private func saveChallenges() {
        StorageService.shared.saveChallenges(dailyChallenges)
    }
    
    private func startDailyRefresh() {
        // Check for new day every hour
        timer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.checkForNewDay()
        }
    }
    
    private func checkForNewDay() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastChallengeDate = dailyChallenges.first?.createdAt {
            if !calendar.isDate(lastChallengeDate, inSameDayAs: today) {
                generateDailyChallenges()
            }
        }
    }
    
    deinit {
        timer?.invalidate()
    }
}

