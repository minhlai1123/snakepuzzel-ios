# Snake Puzzle 3D — iOS Native Edition

A modern, highly polished 3D casual puzzle game built natively with **Swift 5.10**, **SwiftUI**, and **Apple RealityKit**.

---

## 🌟 Key Features

- **High-Angle 2.5D Wide-Board Casual Framing:** High-angle top-down casual perspective (~77° pitch down) framing the sunken 3D arena to occupy 85–89% of portrait iPhone screens.
- **20 Progressive Campaign Levels across 5 Worlds:**
  - *World 1 (Levels 1–4):* Studio Gray — Beginner puzzles (60s timer).
  - *World 2 (Levels 5–8):* Pastel Peach — Easy puzzles (60s timer).
  - *World 3 (Levels 9–12):* Pastel Baby Blue — Medium puzzles (50s timer).
  - *World 4 (Levels 13–16):* Pastel Lavender — Hard multi-snake puzzles (40s timer).
  - *World 5 (Levels 17–20):* Pastel Mint — Expert labyrinth puzzles (35s timer).
- **RealityKit 3D Arena & Cartoon Snake Visuals:**
  - Sunken dark slate arena floor tiles with beveled rounded edges.
  - Volumetric molded white perimeter walls with dedicated escape aperture.
  - Chevron exit ramp with high-contrast directional indicators.
  - Cartoon snakes with big expressive eyes, glossy black pupils, segmented caterpillar bodies, tapered tails, and dynamic 3D corner selection reticles.
- **Standalone Procedural Audio Synthesizer (`SoundManager.swift`):**
  - **Looping Background Music (BGM):** Algorithmic 8.0s acoustic marimba/piano chord progression (C -> G -> Am -> F) synthesized into memory as 16-bit PCM WAV.
  - **SFX:** Bubble pop (`playMove`), ascending chime (`playEscape`), 4-note victory fanfare (`playVictory`), rubbery thud (`playBlocked`), UI click (`playTap`), buzzer down-slide (`playTimeUp`), clock tick (`playTick`).
  - Native haptic feedback via `UIImpactFeedbackGenerator` and `UINotificationFeedbackGenerator`.
- **Interactive SwiftUI HUD & Modals:**
  - Level Select 4x5 grid modal displaying earned 3-star ratings and lock states.
  - Floating top HUD with real-time countdown timer (`⏱ 00:45`), move counter vs. par, and independent Music (`🎵/🔇`) and Sound (`🔊/🔈`) toggles.
  - Canvas confetti particle shower on level clearance.
  - Time's Up modal (`⏰`) with quick retry.
  - Campaign Grand Finale celebration upon clearing Level 20.

---

## 🛠 Tech Stack

- **Language:** Swift 5.10+
- **UI Framework:** SwiftUI
- **3D Engine:** Apple RealityKit + ARView (`.nonAR` mode)
- **Audio Framework:** AVFoundation (`AVAudioPlayer` with in-memory PCM WAV synthesis)
- **Architecture:** Clean MVVM with pure domain separation (`Gameplay/Domain`, `Gameplay/Movement`, `Gameplay/Validation`, `Rendering`, `App`)
- **Compatibility:** iOS 16.0+, iPadOS 16.0+, macOS 13.0+

---

## 🚀 How to Build & Run

### In Xcode (macOS)
1. Double-click or open `Package.swift`:
   ```bash
   open Package.swift
   ```
2. In the target selector at the top of Xcode, select your **iPhone** or an **iOS Simulator** (e.g., iPhone 15 / iPhone 16).
3. Under **Signing & Capabilities**, select your Apple ID (Personal Team).
4. Press **Cmd + R** to build and run the game!

### Via Command Line
```bash
# Build iOS Scheme
xcodebuild -scheme SnakePuzzle3D -destination 'generic/platform=iOS' build

# Run Unit Tests
xcodebuild test -scheme SnakePuzzle3D -destination 'platform=iOS Simulator,name=iPhone 15'
```
