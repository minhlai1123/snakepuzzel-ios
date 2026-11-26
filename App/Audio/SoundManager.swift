import Foundation
import AVFoundation
import UIKit

/// Standalone, zero-dependency procedural audio synthesizer and sound manager for iOS.
/// Synthesizes 44.1 kHz & 22.05 kHz 16-bit PCM WAV audio buffers algorithmically in memory,
/// matching Android's SoundManager 1:1 with zero external asset dependencies.
public final class SoundManager: NSObject, AVAudioPlayerDelegate {
    public static let shared = SoundManager()

    public var isSoundEnabled: Bool = true
    public var isMusicEnabled: Bool = true
    public var isHapticEnabled: Bool = true

    private var playerMove: AVAudioPlayer?
    private var playerEscape: AVAudioPlayer?
    private var playerVictory: AVAudioPlayer?
    private var playerBlocked: AVAudioPlayer?
    private var playerTap: AVAudioPlayer?
    private var playerTimeUp: AVAudioPlayer?
    private var bgmPlayer: AVAudioPlayer?

    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let mediumHaptic = UIImpactFeedbackGenerator(style: .medium)
    private let notificationHaptic = UINotificationFeedbackGenerator()

    private override init() {
        super.init()
        setupAudioSession()
        prepareSynthesizedAudio()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("[SoundManager] Failed to set AVAudioSession category: \(error)")
        }
    }

    private func prepareSynthesizedAudio() {
        if let moveWav = generateMovePopWav() {
            playerMove = try? AVAudioPlayer(data: moveWav)
            playerMove?.prepareToPlay()
        }
        if let escapeWav = generateEscapeChimeWav() {
            playerEscape = try? AVAudioPlayer(data: escapeWav)
            playerEscape?.prepareToPlay()
        }
        if let victoryWav = generateVictoryFanfareWav() {
            playerVictory = try? AVAudioPlayer(data: victoryWav)
            playerVictory?.prepareToPlay()
        }
        if let blockedWav = generateBlockedThudWav() {
            playerBlocked = try? AVAudioPlayer(data: blockedWav)
            playerBlocked?.prepareToPlay()
        }
        if let tapWav = generateTapClickWav() {
            playerTap = try? AVAudioPlayer(data: tapWav)
            playerTap?.prepareToPlay()
        }
        if let timeUpWav = generateTimeUpWav() {
            playerTimeUp = try? AVAudioPlayer(data: timeUpWav)
            playerTimeUp?.prepareToPlay()
        }
        if let bgmWav = generateBgmWav() {
            bgmPlayer = try? AVAudioPlayer(data: bgmWav)
            bgmPlayer?.numberOfLoops = -1 // Infinite looping
            bgmPlayer?.volume = 0.32
            bgmPlayer?.prepareToPlay()
        }
    }

    // MARK: - Background Music Control

    public func startBgm() {
        guard isMusicEnabled else { return }
        if bgmPlayer?.isPlaying == false {
            bgmPlayer?.play()
        }
    }

    public func pauseBgm() {
        if bgmPlayer?.isPlaying == true {
            bgmPlayer?.pause()
        }
    }

    public func resumeBgm() {
        if isMusicEnabled && bgmPlayer?.isPlaying == false {
            bgmPlayer?.play()
        }
    }

    @discardableResult
    public func toggleMusic() -> Bool {
        isMusicEnabled.toggle()
        if isMusicEnabled {
            startBgm()
        } else {
            pauseBgm()
        }
        return isMusicEnabled
    }

    // MARK: - Public SFX Playback Methods

    public func playMove() {
        if isHapticEnabled {
            lightHaptic.impactOccurred()
        }
        guard isSoundEnabled else { return }
        playerMove?.currentTime = 0
        playerMove?.play()
    }

    public func playEscape() {
        if isHapticEnabled {
            notificationHaptic.notificationOccurred(.success)
        }
        guard isSoundEnabled else { return }
        playerEscape?.currentTime = 0
        playerEscape?.play()
    }

    public func playVictory() {
        if isHapticEnabled {
            notificationHaptic.notificationOccurred(.success)
        }
        guard isSoundEnabled else { return }
        playerVictory?.currentTime = 0
        playerVictory?.play()
    }

    public func playBlocked() {
        if isHapticEnabled {
            notificationHaptic.notificationOccurred(.warning)
        }
        guard isSoundEnabled else { return }
        playerBlocked?.currentTime = 0
        playerBlocked?.play()
    }

    public func playTap() {
        if isHapticEnabled {
            mediumHaptic.impactOccurred()
        }
        guard isSoundEnabled else { return }
        playerTap?.currentTime = 0
        playerTap?.play()
    }

    public func playTimeUp() {
        if isHapticEnabled {
            notificationHaptic.notificationOccurred(.error)
        }
        guard isSoundEnabled else { return }
        playerTimeUp?.currentTime = 0
        playerTimeUp?.play()
    }

    public func playTick() {
        if isHapticEnabled {
            lightHaptic.impactOccurred(intensity: 0.5)
        }
        guard isSoundEnabled else { return }
        playerTap?.currentTime = 0
        playerTap?.volume = 0.4
        playerTap?.play()
    }

    // MARK: - Algorithmic 16-Bit PCM WAV Synthesis

    private func buildWav(samples: [Float], sampleRate: Int = 44100) -> Data? {
        let dataSize = samples.count * 2
        let totalSize = 36 + dataSize
        var data = Data()

        // RIFF header
        data.append(contentsOf: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
        var chunkSize = UInt32(totalSize).littleEndian
        data.append(Data(bytes: &chunkSize, count: 4))
        data.append(contentsOf: [0x57, 0x41, 0x56, 0x45]) // "WAVE"

        // fmt chunk
        data.append(contentsOf: [0x66, 0x6D, 0x74, 0x20]) // "fmt "
        var subchunk1Size = UInt32(16).littleEndian
        data.append(Data(bytes: &subchunk1Size, count: 4))
        var audioFormat = UInt16(1).littleEndian // PCM
        data.append(Data(bytes: &audioFormat, count: 2))
        var numChannels = UInt16(1).littleEndian // Mono
        data.append(Data(bytes: &numChannels, count: 2))
        var sRate = UInt32(sampleRate).littleEndian
        data.append(Data(bytes: &sRate, count: 4))
        var byteRate = UInt32(sampleRate * 2).littleEndian
        data.append(Data(bytes: &byteRate, count: 4))
        var blockAlign = UInt16(2).littleEndian
        data.append(Data(bytes: &blockAlign, count: 2))
        var bitsPerSample = UInt16(16).littleEndian
        data.append(Data(bytes: &bitsPerSample, count: 2))

        // data chunk
        data.append(contentsOf: [0x64, 0x61, 0x74, 0x61]) // "data"
        var s2Size = UInt32(dataSize).littleEndian
        data.append(Data(bytes: &s2Size, count: 4))

        // PCM Samples
        for s in samples {
            let clamped = max(-1.0, min(1.0, s))
            var pcm = Int16(clamped * 32767.0).littleEndian
            data.append(Data(bytes: &pcm, count: 2))
        }

        return data
    }

    /// Move sound: Delightful cartoon bubble pop (420 Hz -> 940 Hz with exponential decay)
    private func generateMovePopWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.080
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        for i in 0..<count {
            let t = Float(i) / Float(sr)
            let progress = t / dur
            let freq = 420.0 + 520.0 * Double(progress)
            let env = exp(-Double(progress) * 5.0)
            let wave = sin(2.0 * Double.pi * freq * Double(t))
            samples[i] = Float(wave * env)
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Escape sound: Joyful ascending melodic chime (587 Hz -> 880 Hz / D5 to A5)
    private func generateEscapeChimeWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.250
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        for i in 0..<count {
            let t = Float(i) / Float(sr)
            let wave: Double
            let env: Double
            if t < 0.070 {
                let p = Double(t / 0.070)
                wave = sin(2.0 * Double.pi * 587.33 * Double(t))
                env = 1.0 - (1.0 - p) * 0.2
            } else {
                let t2 = Double(t - 0.070)
                wave = sin(2.0 * Double.pi * 880.00 * t2) + 0.3 * sin(2.0 * Double.pi * 1760.00 * t2)
                env = exp(-t2 * 6.0)
            }
            samples[i] = Float(wave * env * 0.85)
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Victory sound: 4-note celebratory fanfare (C5, E5, G5, C6)
    private func generateVictoryFanfareWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.700
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        let notes: [(time: Double, dur: Double, freq: Double)] = [
            (0.00, 0.12, 523.25), // C5
            (0.12, 0.12, 659.25), // E5
            (0.24, 0.14, 783.99), // G5
            (0.38, 0.32, 1046.50) // C6
        ]

        for i in 0..<count {
            let t = Double(i) / Double(sr)
            var currentSample = 0.0
            for note in notes {
                if t >= note.time && t < (note.time + note.dur) {
                    let localT = t - note.time
                    let env = exp(-localT * 3.5)
                    let wave = sin(2.0 * Double.pi * note.freq * localT) + 0.25 * sin(2.0 * Double.pi * note.freq * 2.0 * localT)
                    currentSample += wave * env
                }
            }
            samples[i] = Float(min(1.0, max(-1.0, currentSample * 0.75)))
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Blocked sound: Low rubbery thud (140 Hz down to 60 Hz pitch drop)
    private func generateBlockedThudWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.120
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        for i in 0..<count {
            let t = Float(i) / Float(sr)
            let progress = Double(t / dur)
            let freq = 140.0 - 70.0 * progress
            let env = exp(-progress * 7.0)
            let wave = sin(2.0 * Double.pi * freq * Double(t))
            samples[i] = Float(wave * env * 0.8)
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Tap click: Crisp 1200 Hz click
    private func generateTapClickWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.025
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        for i in 0..<count {
            let t = Float(i) / Float(sr)
            let progress = Double(t / dur)
            let env = exp(-progress * 16.0)
            let wave = sin(2.0 * Double.pi * 1200.0 * Double(t))
            samples[i] = Float(wave * env * 0.5)
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Time-up sound: Descending buzzer chime (380 Hz -> 220 Hz down-slide)
    private func generateTimeUpWav() -> Data? {
        let sr = 44100
        let dur: Float = 0.400
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        for i in 0..<count {
            let t = Float(i) / Float(sr)
            let progress = Double(t / dur)
            let freq = 380.0 - 160.0 * progress
            let env = exp(-progress * 3.5)
            let wave = sin(2.0 * Double.pi * freq * Double(t)) + 0.35 * sin(4.0 * Double.pi * freq * Double(t))
            samples[i] = Float(max(-1.0, min(1.0, wave * env * 0.7)))
        }
        return buildWav(samples: samples, sampleRate: sr)
    }

    /// Background Music: Seamless 8.0-second looping casual puzzle melody (22,050 Hz)
    private func generateBgmWav() -> Data? {
        let sr = 22050
        let dur: Float = 8.0
        let count = Int(dur * Float(sr))
        var samples = [Float](repeating: 0, count: count)

        let notes: [(start: Double, freq: Double)] = [
            // Bar 1: C major
            (0.00, 261.63), (0.25, 329.63), (0.50, 392.00), (0.75, 523.25),
            (1.00, 392.00), (1.25, 329.63), (1.50, 392.00), (1.75, 329.63),
            // Bar 2: G major
            (2.00, 246.94), (2.25, 293.66), (2.50, 392.00), (2.75, 493.88),
            (3.00, 392.00), (3.25, 293.66), (3.50, 392.00), (3.75, 293.66),
            // Bar 3: A minor
            (4.00, 220.00), (4.25, 261.63), (4.50, 329.63), (4.75, 440.00),
            (5.00, 329.63), (5.25, 261.63), (5.50, 329.63), (5.75, 261.63),
            // Bar 4: F major
            (6.00, 174.61), (6.25, 220.00), (6.50, 261.63), (6.75, 349.23),
            (7.00, 329.63), (7.25, 293.66), (7.50, 261.63), (7.75, 293.66)
        ]

        let bassNotes: [(start: Double, dur: Double, freq: Double)] = [
            (0.0, 2.0, 130.81), // C3
            (2.0, 2.0, 98.00),  // G2
            (4.0, 2.0, 110.00), // A2
            (6.0, 2.0, 87.31)   // F2
        ]

        for i in 0..<count {
            let t = Double(i) / Double(sr)
            var sum = 0.0

            for n in notes {
                if t >= n.start && t < (n.start + 0.50) {
                    let lt = t - n.start
                    let env = exp(-lt * 4.5) * (1.0 - exp(-lt * 80.0))
                    let wave = sin(2.0 * Double.pi * n.freq * lt) + 0.35 * sin(4.0 * Double.pi * n.freq * lt) + 0.15 * sin(6.0 * Double.pi * n.freq * lt)
                    sum += wave * env * 0.28
                }
            }

            for b in bassNotes {
                if t >= b.start && t < (b.start + b.dur) {
                    let lt = t - b.start
                    let env = exp(-lt * 1.5) * (1.0 - exp(-lt * 40.0))
                    let wave = sin(2.0 * Double.pi * b.freq * lt) + 0.3 * sin(4.0 * Double.pi * b.freq * lt)
                    sum += wave * env * 0.22
                }
            }

            samples[i] = Float(max(-0.95, min(0.95, sum)))
        }

        return buildWav(samples: samples, sampleRate: sr)
    }
}
