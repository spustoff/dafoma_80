//
//  MiniGameView.swift
//  TimeTrail
//

import SwiftUI

struct FallingObject: Identifiable {
    let id = UUID()
    var position: CGPoint
    var speed: CGFloat
    let size: CGFloat
    let type: ObjectType
    var isHit: Bool = false
    
    enum ObjectType: CaseIterable {
        case target
        case bonus
        case bomb
        
        var icon: String {
            switch self {
            case .target: return "circle.fill"
            case .bonus: return "star.fill"
            case .bomb: return "xmark.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .target: return Color(hex: "9C836A")
            case .bonus: return .yellow
            case .bomb: return .red
            }
        }
        
        var points: Int {
            switch self {
            case .target: return 10
            case .bonus: return 25
            case .bomb: return -20
            }
        }
    }
}

struct Bullet: Identifiable {
    let id = UUID()
    var position: CGPoint
}

struct MiniGameView: View {
    @ObservedObject var viewModel: GameViewModel
    let accentColor: Color
    @Environment(\.presentationMode) var presentationMode
    
    @State private var objects: [FallingObject] = []
    @State private var bullets: [Bullet] = []
    @State private var playerX: CGFloat = UIScreen.main.bounds.width / 2
    @State private var score: Int = 0
    @State private var timeRemaining: Int = 30
    @State private var isGameActive: Bool = false
    @State private var gameTimer: Timer?
    @State private var spawnTimer: Timer?
    @State private var updateTimer: Timer?
    @State private var showGameOver: Bool = false
    
    private let playerSize: CGFloat = 50
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        stopGame()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(accentColor)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Score")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                        Text("\(score)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Time")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                        Text("\(timeRemaining)s")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(timeRemaining <= 10 ? .red : .black)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.white)
                
                // Game Area
                GeometryReader { geometry in
                    ZStack {
                        // Background
                        Color.gray.opacity(0.05)
                        
                        if isGameActive {
                            // Falling objects
                            ForEach(objects) { object in
                                if !object.isHit {
                                    Image(systemName: object.type.icon)
                                        .font(.system(size: object.size))
                                        .foregroundColor(object.type.color)
                                        .position(object.position)
                                }
                            }
                            
                            // Bullets
                            ForEach(bullets) { bullet in
                                Circle()
                                    .fill(accentColor)
                                    .frame(width: 8, height: 8)
                                    .position(bullet.position)
                            }
                            
                            // Player (spaceship at bottom)
                            VStack(spacing: 2) {
                                Image(systemName: "arrowtriangle.up.fill")
                                    .font(.system(size: playerSize))
                                    .foregroundColor(accentColor)
                            }
                            .position(x: playerX, y: geometry.size.height - 60)
                        } else if !showGameOver {
                            // Start screen
                            VStack(spacing: 20) {
                                Image(systemName: "airplane")
                                    .font(.system(size: 80, weight: .thin))
                                    .foregroundColor(accentColor)
                                
                                Text("Space Shooter")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.black)
                                
                                VStack(spacing: 8) {
                                    Text("🎯 Tap left/right to move")
                                    Text("🔫 Tap SHOOT to fire")
                                    Text("⭐ Hit circles and stars")
                                    Text("💣 Avoid red bombs!")
                                }
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                                
                                Button(action: startGame) {
                                    Text("Start Game")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(width: 200, height: 56)
                                        .background(accentColor)
                                        .cornerRadius(16)
                                }
                                .padding(.top, 10)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                }
                
                // Controls (only show during game)
                if isGameActive {
                    HStack(spacing: 20) {
                        // Move Left
                        Button(action: {
                            withAnimation(.linear(duration: 0.1)) {
                                playerX = max(50, playerX - 50)
                            }
                        }) {
                            Image(systemName: "arrowtriangle.left.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .frame(width: 80, height: 80)
                                .background(accentColor)
                                .cornerRadius(16)
                        }
                        
                        // Shoot
                        Button(action: shoot) {
                            VStack(spacing: 4) {
                                Image(systemName: "scope")
                                    .font(.system(size: 30))
                                Text("SHOOT")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(width: 100, height: 80)
                            .background(Color.green)
                            .cornerRadius(16)
                        }
                        
                        // Move Right
                        Button(action: {
                            withAnimation(.linear(duration: 0.1)) {
                                playerX = min(screenWidth - 50, playerX + 50)
                            }
                        }) {
                            Image(systemName: "arrowtriangle.right.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .frame(width: 80, height: 80)
                                .background(accentColor)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.white)
                }
            }
            
            // Game Over overlay
            if showGameOver {
                VStack(spacing: 20) {
                    Image(systemName: "flag.checkered")
                        .font(.system(size: 60))
                        .foregroundColor(accentColor)
                    
                    Text("Game Over!")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Final Score")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                    
                    Text("\(score)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(accentColor)
                    
                    if score > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("+\(score / 10) XP earned!")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.black)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.yellow.opacity(0.2))
                        .cornerRadius(20)
                    }
                    
                    HStack(spacing: 16) {
                        Button(action: {
                            resetGame()
                            startGame()
                        }) {
                            Text("Play Again")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 140, height: 50)
                                .background(accentColor)
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            stopGame()
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Close")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(accentColor)
                                .frame(width: 140, height: 50)
                                .background(accentColor.opacity(0.15))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.top, 10)
                }
                .padding(40)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(radius: 20)
                .padding(.horizontal, 40)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
    }
    
    private func startGame() {
        isGameActive = true
        showGameOver = false
        score = 0
        timeRemaining = 30
        objects = []
        bullets = []
        playerX = screenWidth / 2
        
        // Game timer (countdown)
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                endGame()
            }
        }
        
        // Spawn timer (create falling objects)
        spawnTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { _ in
            spawnObject()
        }
        
        // Update timer (move objects and bullets)
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateGame()
        }
    }
    
    private func stopGame() {
        isGameActive = false
        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        updateTimer?.invalidate()
        gameTimer = nil
        spawnTimer = nil
        updateTimer = nil
    }
    
    private func endGame() {
        stopGame()
        
        // Award XP based on score
        if score > 0 {
            let xpEarned = score / 10
            viewModel.userProgress.experiencePoints += xpEarned
            viewModel.userProgress.totalPoints += score
            
            // Check for level up
            while viewModel.userProgress.experiencePoints >= viewModel.userProgress.nextLevelXP {
                viewModel.userProgress.experiencePoints -= viewModel.userProgress.nextLevelXP
                viewModel.userProgress.level += 1
            }
            
            StorageService.shared.saveProgress(viewModel.userProgress)
        }
        
        withAnimation {
            showGameOver = true
        }
    }
    
    private func resetGame() {
        score = 0
        timeRemaining = 30
        objects = []
        bullets = []
        showGameOver = false
        playerX = screenWidth / 2
    }
    
    private func spawnObject() {
        guard isGameActive else { return }
        
        // Random type with weights
        let random = Int.random(in: 0..<100)
        let type: FallingObject.ObjectType
        if random < 60 {
            type = .target
        } else if random < 85 {
            type = .bonus
        } else {
            type = .bomb
        }
        
        let object = FallingObject(
            position: CGPoint(
                x: CGFloat.random(in: 50...(screenWidth - 50)),
                y: 0
            ),
            speed: CGFloat.random(in: 2...4),
            size: CGFloat.random(in: 35...50),
            type: type
        )
        
        objects.append(object)
    }
    
    private func shoot() {
        guard isGameActive else { return }
        
        let bullet = Bullet(position: CGPoint(x: playerX, y: screenHeight - 100))
        bullets.append(bullet)
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func updateGame() {
        guard isGameActive else { return }
        
        // Move falling objects down
        for index in objects.indices {
            objects[index].position.y += objects[index].speed
        }
        
        // Remove objects that are off screen
        objects.removeAll { $0.position.y > screenHeight }
        
        // Move bullets up
        for index in bullets.indices {
            bullets[index].position.y -= 8
        }
        
        // Remove bullets that are off screen
        bullets.removeAll { $0.position.y < 0 }
        
        // Check collisions
        checkCollisions()
    }
    
    private func checkCollisions() {
        var bulletsToRemove: Set<UUID> = []
        var objectsToRemove: Set<UUID> = []
        
        for bullet in bullets {
            for object in objects where !object.isHit {
                let distance = sqrt(
                    pow(bullet.position.x - object.position.x, 2) +
                    pow(bullet.position.y - object.position.y, 2)
                )
                
                if distance < object.size / 2 + 10 {
                    // Hit!
                    bulletsToRemove.insert(bullet.id)
                    objectsToRemove.insert(object.id)
                    
                    score += object.type.points
                    
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                    
                    break
                }
            }
        }
        
        // Remove hit bullets and objects
        bullets.removeAll { bulletsToRemove.contains($0.id) }
        objects.removeAll { objectsToRemove.contains($0.id) }
    }
}
