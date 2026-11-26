import SwiftUI

/// Victory celebration modal displayed upon completing a level or the entire 20-level campaign.
public struct VictoryModal: View {
    public let levelId: Int
    public let movesCount: Int
    public let parMoves: Int
    public let timeTaken: Int
    public let timeLimit: Int
    public let onNextLevel: () -> Void
    public let onReplayCampaign: () -> Void
    public let onOpenLevelSelect: () -> Void

    public init(
        levelId: Int,
        movesCount: Int,
        parMoves: Int,
        timeTaken: Int = 0,
        timeLimit: Int = 60,
        onNextLevel: @escaping () -> Void,
        onReplayCampaign: @escaping () -> Void,
        onOpenLevelSelect: @escaping () -> Void
    ) {
        self.levelId = levelId
        self.movesCount = movesCount
        self.parMoves = parMoves
        self.timeTaken = timeTaken
        self.timeLimit = timeLimit
        self.onNextLevel = onNextLevel
        self.onReplayCampaign = onReplayCampaign
        self.onOpenLevelSelect = onOpenLevelSelect
    }

    private var isGrandFinale: Bool {
        return levelId >= 20
    }

    private var starCount: Int {
        if movesCount <= parMoves { return 3 }
        if movesCount <= Int(Double(parMoves) * 1.5) { return 2 }
        return 1
    }

    private var complimentTitle: String {
        if isGrandFinale { return "CAMPAIGN COMPLETED!" }
        switch levelId % 4 {
        case 1: return "SUBLIME!"
        case 2: return "FABULOUS!"
        case 3: return "EXCELLENT!"
        default: return "AMAZING!"
        }
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.50)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                // Celebration Emoji
                Text(isGrandFinale ? "🏆" : "🥳")
                    .font(.system(size: 60))
                    .padding(.top, 4)

                // Congratulatory Title
                Text(complimentTitle)
                    .font(.system(size: isGrandFinale ? 22 : 26, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.06, green: 0.73, blue: 0.51))
                    .tracking(0.8)
                    .multilineTextAlignment(.center)

                Text(isGrandFinale ? "MASTER PUZZLER CONQUERED ALL 20 LEVELS!" : "LEVEL \(levelId) COMPLETED")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.39, green: 0.45, blue: 0.55))
                    .tracking(0.5)
                    .multilineTextAlignment(.center)

                // 3-Star Rating
                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { idx in
                        Text(idx <= starCount ? "★" : "☆")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(idx <= starCount ? Color(red: 0.98, green: 0.75, blue: 0.14) : Color(red: 0.80, green: 0.84, blue: 0.89))
                    }
                }
                .padding(.vertical, 4)

                // Moves Statistic
                Text("Cleared in \(movesCount) moves! (Target: \(parMoves))")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.20, green: 0.25, blue: 0.33))

                if timeTaken > 0 {
                    Text("Time: \(timeTaken)s / \(timeLimit)s")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.39, green: 0.45, blue: 0.55))
                }

                Spacer().frame(height: 10)

                // Action Buttons
                if isGrandFinale {
                    Button(action: {
                        SoundManager.shared.playTap()
                        onReplayCampaign()
                    }) {
                        Text("↺  REPLAY FROM LEVEL 1")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color(red: 0.06, green: 0.73, blue: 0.51))
                            .cornerRadius(16)
                    }

                    Button(action: {
                        SoundManager.shared.playTap()
                        onOpenLevelSelect()
                    }) {
                        Text("▦  CHOOSE ANY LEVEL")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(red: 0.80, green: 0.84, blue: 0.89), lineWidth: 1.5)
                            )
                    }
                } else {
                    Button(action: {
                        SoundManager.shared.playTap()
                        onNextLevel()
                    }) {
                        Text("NEXT LEVEL  ➔")
                            .font(.system(size: 17, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color(red: 0.06, green: 0.73, blue: 0.51))
                            .cornerRadius(16)
                    }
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
