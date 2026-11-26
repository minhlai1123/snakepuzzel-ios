import SwiftUI
#if canImport(SnakePuzzle3DDomain)
import SnakePuzzle3DDomain
#endif

/// 4x5 Grid Level Selection Modal displaying all 20 progressive campaign levels.
/// Highlights the current level, displays 1-3 earned stars, and marks locked levels.
public struct LevelSelectModal: View {
    public let currentLevelId: Int
    public let highestUnlocked: Int
    public let onSelectLevel: (Int) -> Void
    public let onClose: () -> Void

    public init(
        currentLevelId: Int,
        highestUnlocked: Int,
        onSelectLevel: @escaping (Int) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.currentLevelId = currentLevelId
        self.highestUnlocked = highestUnlocked
        self.onSelectLevel = onSelectLevel
        self.onClose = onClose
    }

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    public var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }

            VStack(spacing: 16) {
                // Header
                VStack(spacing: 4) {
                    Text("SELECT LEVEL")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                        .tracking(0.5)

                    Text("20 Progressive Campaign Levels")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.39, green: 0.45, blue: 0.55))
                }
                .padding(.top, 8)

                // 4x5 Grid
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(1...20, id: \.self) { lvlId in
                        let isUnlocked = lvlId <= highestUnlocked
                        let isCurrent = lvlId == currentLevelId
                        let stars = CampaignProgressManager.shared.getLevelStars(lvlId)

                        Button(action: {
                            if isUnlocked {
                                SoundManager.shared.playTap()
                                onSelectLevel(lvlId)
                            }
                        }) {
                            VStack(spacing: 2) {
                                if isUnlocked {
                                    Text("\(lvlId)")
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundColor(isCurrent ? .white : Color(red: 0.06, green: 0.09, blue: 0.16))

                                    if stars > 0 {
                                        Text(String(repeating: "★", count: stars))
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(isCurrent ? Color(red: 1.0, green: 0.84, blue: 0.0) : Color(red: 0.96, green: 0.62, blue: 0.04))
                                    } else {
                                        Text(" ")
                                            .font(.system(size: 10))
                                    }
                                } else {
                                    Text("🔒")
                                        .font(.system(size: 16))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(
                                        isCurrent ? Color(red: 0.06, green: 0.73, blue: 0.51) :
                                        (isUnlocked ? Color(red: 0.95, green: 0.96, blue: 0.98) : Color(red: 0.89, green: 0.91, blue: 0.94).opacity(0.6))
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(isCurrent ? Color(red: 0.02, green: 0.59, blue: 0.41) : Color.clear, lineWidth: 2)
                            )
                        }
                        .disabled(!isUnlocked)
                    }
                }
                .padding(.horizontal, 4)

                // Close Button
                Button(action: {
                    SoundManager.shared.playTap()
                    onClose()
                }) {
                    Text("CLOSE")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color(red: 0.06, green: 0.09, blue: 0.16))
                        .cornerRadius(14)
                }
                .padding(.top, 4)
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 24, x: 0, y: 10)
            )
            .padding(.horizontal, 24)
        }
    }
}
