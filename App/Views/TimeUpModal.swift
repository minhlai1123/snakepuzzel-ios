import SwiftUI

/// Modal displayed when time runs out on a level.
public struct TimeUpModal: View {
    public let levelId: Int
    public let difficulty: String
    public let onRetry: () -> Void
    public let onOpenLevelSelect: () -> Void

    public init(
        levelId: Int,
        difficulty: String,
        onRetry: @escaping () -> Void,
        onOpenLevelSelect: @escaping () -> Void
    ) {
        self.levelId = levelId
        self.difficulty = difficulty
        self.onRetry = onRetry
        self.onOpenLevelSelect = onOpenLevelSelect
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.50)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                // Clock Emoji
                Text("⏰")
                    .font(.system(size: 60))
                    .padding(.top, 4)

                // Warning Title
                Text("TIME'S UP!")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.94, green: 0.27, blue: 0.27))
                    .tracking(0.8)

                Text("LEVEL \(levelId) (\(difficulty.uppercased()))")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.39, green: 0.45, blue: 0.55))
                    .tracking(0.5)

                Text("You ran out of time for this puzzle!\nThink fast and try again.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.20, green: 0.25, blue: 0.33))
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 4)

                Spacer().frame(height: 10)

                // Retry Button
                Button(action: {
                    SoundManager.shared.playTap()
                    onRetry()
                }) {
                    Text("↺  TRY AGAIN")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(red: 0.06, green: 0.73, blue: 0.51))
                        .cornerRadius(16)
                }

                // Choose Level Button
                Button(action: {
                    SoundManager.shared.playTap()
                    onOpenLevelSelect()
                }) {
                    Text("▦  CHOOSE LEVEL")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 0.80, green: 0.84, blue: 0.89), lineWidth: 1.5)
                        )
                }
            }
            .padding(26)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.25), radius: 24, x: 0, y: 12)
            )
            .padding(.horizontal, 28)
        }
    }
}
