import SwiftUI
import RealityKit
#if canImport(SnakePuzzle3DDomain)
import SnakePuzzle3DDomain
#endif
#if canImport(SnakePuzzle3DRendering)
import SnakePuzzle3DRendering
#endif

public struct GameBoardView: View {
    @StateObject private var renderer = RealityKitRenderer()
    @State private var currentLevelIndex: Int = 1
    @State private var currentLevel: LevelDefinition?
    @State private var boardState: BoardState?
    @State private var selectedSnakeId: String? = "snake_red"
    @State private var movesCount: Int = 0
    @State private var statusMessage: String = "Swipe to slither!"
    @State private var isVictory: Bool = false
    @State private var showLevelSelect: Bool = false
    @State private var soundEnabled: Bool = true
    @State private var musicEnabled: Bool = true
    @State private var timeRemaining: Int = 60
    @State private var isTimeUp: Bool = false
    @State private var confettiParticles: [ConfettiParticle] = []

    private let movementStrategy: MovementStrategy = SwipeToSteerStrategy()
    private let confettiTimer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()
    private let countdownTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    public init() {}

    // Dynamic 5-World Pastel Theme Color
    private var worldThemeColor: Color {
        let worldIdx = ((currentLevelIndex - 1) / 4)
        switch worldIdx {
        case 0: return Color(red: 0.91, green: 0.92, blue: 0.94) // World 1: Studio Gray
        case 1: return Color(red: 1.00, green: 0.86, blue: 0.85) // World 2: Pastel Peach
        case 2: return Color(red: 0.86, green: 0.92, blue: 0.99) // World 3: Pastel Baby Blue
        case 3: return Color(red: 0.94, green: 0.89, blue: 0.99) // World 4: Pastel Lavender
        default: return Color(red: 0.88, green: 0.96, blue: 0.92) // World 5: Pastel Mint
        }
    }

    public var body: some View {
        ZStack {
            // 1. Dynamic 5-World Pastel Ambient Canvas
            worldThemeColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: currentLevelIndex)

            // 2. RealityKit 3D Scene View
            RealityViewContainer(renderer: renderer)
                .ignoresSafeArea()

            // 3. Transparent Gesture Interaction Layer (Unified Tap & Swipe)
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { value in
                            let dist = hypot(value.translation.width, value.translation.height)
                            if dist < 14 {
                                cycleNextSnake()
                            } else if dist >= 25 {
                                handleSwipe(translation: value.translation)
                            }
                        }
                )
                .disabled(isVictory || showLevelSelect || isTimeUp)

            // 4. Confetti Shower Layer
            if !confettiParticles.isEmpty {
                ConfettiView(particles: $confettiParticles)
            }

            // 5. Floating Modern HUD Overlay
            VStack {
                // Top Action Bar
                HStack(spacing: 8) {
                    // Level Badge & Countdown Timer
                    HStack(spacing: 6) {
                        // Level Badge Capsule (Clickable -> Opens Level Select)
                        Button(action: {
                            SoundManager.shared.playTap()
                            showLevelSelect = true
                        }) {
                            HStack(spacing: 4) {
                                Text("★ L\(currentLevelIndex)")
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                    .tracking(0.5)

                                Text("▾")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color(red: 0.06, green: 0.73, blue: 0.51))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Color(red: 0.06, green: 0.09, blue: 0.16))
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)
                        }

                        // Countdown Timer Pill
                        HStack(spacing: 3) {
                            Text("⏱")
                                .font(.system(size: 11))

                            let m = timeRemaining / 60
                            let s = timeRemaining % 60
                            Text(String(format: "%02d:%02d", m, s))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(timeRemaining <= 15 ? .white : Color(red: 0.06, green: 0.09, blue: 0.16))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 7)
                        .background(
                            timeRemaining <= 5 ? Color(red: 0.94, green: 0.27, blue: 0.27) :
                            (timeRemaining <= 15 ? Color(red: 0.96, green: 0.62, blue: 0.04) : Color.white)
                        )
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                    }

                    // Move Counter
                    HStack(spacing: 3) {
                        Text("M:")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.39, green: 0.45, blue: 0.55))

                        let par = currentLevel?.parMoves ?? 15
                        Text("\(movesCount)")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(movesCount <= par ? Color(red: 0.06, green: 0.73, blue: 0.51) : Color(red: 0.96, green: 0.62, blue: 0.04))

                        Text("/\(par)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.58, green: 0.64, blue: 0.72))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 7)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)

                    Spacer()

                    // Action Buttons Row: Level Select, Music, Sound, Restart
                    HStack(spacing: 6) {
                        // Level Select
                        Button(action: {
                            SoundManager.shared.playTap()
                            showLevelSelect = true
                        }) {
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
                        }

                        // Music Toggle
                        Button(action: {
                            musicEnabled = SoundManager.shared.toggleMusic()
                            SoundManager.shared.playTap()
                        }) {
                            Image(systemName: musicEnabled ? "music.note" : "speaker.slash")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
                        }

                        // Sound Toggle
                        Button(action: {
                            soundEnabled.toggle()
                            SoundManager.shared.isSoundEnabled = soundEnabled
                            SoundManager.shared.playTap()
                        }) {
                            Image(systemName: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
                        }

                        // Restart
                        Button(action: {
                            SoundManager.shared.playTap()
                            loadLevel(currentLevelIndex)
                        }) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .black))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 8)

                Spacer()

                // Bottom Floating Snake Switcher
                if let state = boardState {
                    let activeSnakes = state.snakes.values.filter { !$0.isEscaped }
                    if activeSnakes.count > 1 {
                        HStack(spacing: 8) {
                            ForEach(Array(state.snakes.values), id: \.id) { snake in
                                let isSelected = (snake.id == selectedSnakeId)
                                let chipColor = colorForSnakePalette(snake.colorPalette)
                                let snakeName = displayNameForPalette(snake.colorPalette)

                                Button(action: {
                                    if !snake.isEscaped {
                                        SoundManager.shared.playTap()
                                        selectedSnakeId = snake.id
                                        renderer.setSelectedSnake(snake.id)
                                    }
                                }) {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(snake.isEscaped ? Color(red: 0.80, green: 0.84, blue: 0.89) : chipColor)
                                            .frame(width: isSelected ? 14 : 10, height: isSelected ? 14 : 10)

                                        if isSelected && !snake.isEscaped {
                                            Text(snakeName)
                                                .font(.system(size: 12, weight: .black, design: .rounded))
                                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                                        }
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(isSelected ? chipColor.opacity(0.25) : Color.clear)
                                    .cornerRadius(12)
                                }
                                .disabled(snake.isEscaped)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.94))
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.16), radius: 10, x: 0, y: 4)
                        .padding(.bottom, 16)
                    }
                }
            }

            // 6. Level Select Modal
            if showLevelSelect {
                LevelSelectModal(
                    currentLevelId: currentLevelIndex,
                    highestUnlocked: CampaignProgressManager.shared.highestUnlockedLevel,
                    onSelectLevel: { lvl in
                        showLevelSelect = false
                        loadLevel(lvl)
                    },
                    onClose: {
                        showLevelSelect = false
                    }
                )
            }

            // 7. Victory Modal
            if isVictory {
                let par = currentLevel?.parMoves ?? 15
                let timeLimit = currentLevel?.timeLimitSeconds ?? 60
                let timeTaken = max(1, timeLimit - timeRemaining)
                VictoryModal(
                    levelId: currentLevelIndex,
                    movesCount: movesCount,
                    parMoves: par,
                    timeTaken: timeTaken,
                    timeLimit: timeLimit,
                    onNextLevel: {
                        isVictory = false
                        loadLevel(currentLevelIndex + 1)
                    },
                    onReplayCampaign: {
                        isVictory = false
                        loadLevel(1)
                    },
                    onOpenLevelSelect: {
                        isVictory = false
                        showLevelSelect = true
                    }
                )
            }

            // 8. Time's Up Modal
            if isTimeUp {
                TimeUpModal(
                    levelId: currentLevelIndex,
                    difficulty: currentLevel?.difficulty ?? "NORMAL",
                    onRetry: {
                        isTimeUp = false
                        loadLevel(currentLevelIndex)
                    },
                    onOpenLevelSelect: {
                        isTimeUp = false
                        showLevelSelect = true
                    }
                )
            }
        }
        .onAppear {
            SoundManager.shared.startBgm()
            let startLvl = CampaignProgressManager.shared.highestUnlockedLevel
            loadLevel(startLvl)
        }
        .onReceive(confettiTimer) { _ in
            updateConfettiPhysics()
        }
        .onReceive(countdownTimer) { _ in
            guard !isVictory, !isTimeUp, !showLevelSelect, boardState != nil else { return }
            if timeRemaining > 0 {
                timeRemaining -= 1
                if timeRemaining >= 1 && timeRemaining <= 5 {
                    SoundManager.shared.playTick()
                }
                if timeRemaining <= 0 {
                    isTimeUp = true
                    SoundManager.shared.playTimeUp()
                }
            }
        }
    }

    // MARK: - Level Management

    private func loadLevel(_ levelId: Int) {
        let safeId = max(1, min(levelId, 20))
        do {
            let level = try LevelLoader.shared.loadLevel(levelId: safeId)
            self.currentLevelIndex = safeId
            self.currentLevel = level
            self.boardState = level.toBoardState()
            self.movesCount = 0
            self.isVictory = false
            self.showLevelSelect = false
            self.timeRemaining = level.timeLimitSeconds
            self.isTimeUp = false
            self.statusMessage = "Level \(safeId) (\(level.difficulty)): Time limit \(level.timeLimitSeconds)s!"

            let firstActive = level.snakes.first?.id ?? "snake_red"
            self.selectedSnakeId = firstActive
            renderer.buildScene(from: level, selectedSnake: firstActive)
        } catch {
            print("[GameBoardView] Error loading level \(levelId): \(error)")
        }
    }

    // MARK: - Gestures & Movement

    private func cycleNextSnake() {
        guard let state = boardState else { return }
        let activeSnakes = state.snakes.values.filter { !$0.isEscaped }
        if activeSnakes.count > 1 {
            let currentIdx = activeSnakes.firstIndex(where: { $0.id == selectedSnakeId }) ?? 0
            let nextSnake = activeSnakes[(currentIdx + 1) % activeSnakes.count]
            selectedSnakeId = nextSnake.id
            renderer.setSelectedSnake(nextSnake.id)
            SoundManager.shared.playTap()
        }
    }

    private func handleSwipe(translation: CGSize) {
        guard var state = boardState, let sId = selectedSnakeId, let snake = state.snakes[sId], !snake.isEscaped else { return }

        let direction: GridDirection
        if abs(translation.width) > abs(translation.height) {
            direction = translation.width > 0 ? .east : .west
        } else {
            direction = translation.height > 0 ? .south : .north
        }

        let oldSegments = snake.segments
        let headPos = snake.head
        let result = movementStrategy.executeMove(state: &state, snakeId: sId, direction: direction)

        switch result {
        case .success(let movedSnakeId, _, _):
            self.boardState = state
            self.movesCount = state.movesCount
            SoundManager.shared.playMove()
            let newSegments = state.snakes[movedSnakeId]?.segments ?? []
            renderer.animateMove(snakeId: movedSnakeId, oldSegments: oldSegments, newSegments: newSegments, direction: direction)

        case .escaped(let escapedSnakeId):
            self.boardState = state
            self.movesCount = state.movesCount
            SoundManager.shared.playEscape()
            triggerConfetti(count: 60)
            renderer.animateEscape(snakeId: escapedSnakeId, segments: oldSegments, direction: direction) {
                self.selectedSnakeId = state.snakes.values.first(where: { !$0.isEscaped })?.id
                if let nextId = self.selectedSnakeId {
                    self.renderer.setSelectedSnake(nextId)
                }
            }

        case .levelWon:
            self.boardState = state
            self.movesCount = state.movesCount
            let par = currentLevel?.parMoves ?? 15
            CampaignProgressManager.shared.recordLevelCompletion(levelId: currentLevelIndex, moves: movesCount, parMoves: par)
            SoundManager.shared.playVictory()
            triggerConfetti(count: 120)
            renderer.animateEscape(snakeId: sId, segments: oldSegments, direction: direction) {
                self.isVictory = true
            }

        case .blockedWall, .blockedObstacle, .blockedSnake, .blockedSelf:
            SoundManager.shared.playBlocked()
            renderer.animateBlocked(snakeId: sId, headPos: headPos, direction: direction)

        case .unknownSnake:
            break
        }
    }

    // MARK: - Confetti Physics

    private func triggerConfetti(count: Int) {
        let colors: [Color] = [
            Color(red: 1.0, green: 0.22, blue: 0.15),
            Color(red: 1.0, green: 0.75, blue: 0.05),
            Color(red: 0.16, green: 0.80, blue: 0.28),
            Color(red: 0.05, green: 0.80, blue: 0.95),
            Color(red: 1.0, green: 0.18, blue: 0.55),
            Color(red: 0.55, green: 0.36, blue: 0.96)
        ]

        var newParticles: [ConfettiParticle] = []
        for _ in 0..<count {
            let p = ConfettiParticle(
                x: CGFloat.random(in: 40...360),
                y: CGFloat.random(in: 100...260),
                vx: CGFloat.random(in: -7...7),
                vy: CGFloat.random(in: -14...(-5)),
                size: CGFloat.random(in: 8...16),
                color: colors.randomElement() ?? .yellow,
                rotation: Double.random(in: 0...360),
                vRot: Double.random(in: -18...18)
            )
            newParticles.append(p)
        }
        confettiParticles.append(contentsOf: newParticles)
    }

    private func updateConfettiPhysics() {
        guard !confettiParticles.isEmpty else { return }
        for idx in confettiParticles.indices {
            confettiParticles[idx].x += confettiParticles[idx].vx
            confettiParticles[idx].y += confettiParticles[idx].vy
            confettiParticles[idx].vy += 0.85 // Gravity
            confettiParticles[idx].vx *= 0.98 // Air drag
            confettiParticles[idx].rotation += confettiParticles[idx].vRot
            confettiParticles[idx].alpha -= 0.014
        }
        confettiParticles.removeAll(where: { $0.alpha <= 0 || $0.y > 1000 })
    }

    // MARK: - Color Palette Helpers

    private func colorForSnakePalette(_ palette: String) -> Color {
        switch palette {
        case "RED_STRIPED": return Color(red: 1.0, green: 0.22, blue: 0.15)
        case "YELLOW_STRIPED": return Color(red: 1.0, green: 0.75, blue: 0.05)
        case "CYAN_STRIPED": return Color(red: 0.05, green: 0.80, blue: 0.95)
        case "PINK_STRIPED": return Color(red: 1.0, green: 0.18, blue: 0.55)
        default: return Color(red: 0.16, green: 0.80, blue: 0.28)
        }
    }

    private func displayNameForPalette(_ palette: String) -> String {
        switch palette {
        case "RED_STRIPED": return "Red"
        case "YELLOW_STRIPED": return "Yellow"
        case "CYAN_STRIPED": return "Cyan"
        case "PINK_STRIPED": return "Pink"
        default: return "Green"
        }
    }
}

/// SwiftUI UIViewRepresentable bridging RealityKit's ARView
public struct RealityViewContainer: UIViewRepresentable {
    @ObservedObject var renderer: RealityKitRenderer

    public func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        arView.environment.background = .color(.clear)

        // Root scene anchor
        let anchor = AnchorEntity(world: [0, 0, 0])
        anchor.addChild(renderer.rootEntity)
        arView.scene.addAnchor(anchor)

        // High-angle 2.5D casual perspective camera (~77° pitch down)
        // Positioned close so the board fills ~85-89% width of portrait screens
        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 44
        let cameraAnchor = AnchorEntity(world: [0, 8.2, 1.8])
        cameraAnchor.look(at: [0, 0, 0], from: [0, 8.2, 1.8], relativeTo: nil)
        cameraAnchor.addChild(camera)
        arView.scene.addAnchor(cameraAnchor)

        return arView
    }

    public func updateUIView(_ uiView: ARView, context: Context) {}
}

@main
public struct SnakePuzzleApp: App {
    public init() {}

    public var body: some SwiftUI.Scene {
        WindowGroup {
            GameBoardView()
        }
    }
}
