import SwiftUI

public struct ConfettiParticle: Identifiable {
    public let id = UUID()
    public var x: CGFloat
    public var y: CGFloat
    public var vx: CGFloat
    public var vy: CGFloat
    public let size: CGFloat
    public let color: Color
    public var rotation: Double
    public var vRot: Double
    public var alpha: Double = 1.0
}

/// Dynamic canvas-based confetti particle explosion for victory and escape celebrations
public struct ConfettiView: View {
    @Binding var particles: [ConfettiParticle]

    public init(particles: Binding<[ConfettiParticle]>) {
        self._particles = particles
    }

    public var body: some View {
        Canvas { context, size in
            for p in particles {
                var ctx = context
                ctx.opacity = max(0, min(1, p.alpha))
                ctx.translateBy(x: p.x, y: p.y)
                ctx.rotate(by: Angle(degrees: p.rotation))

                let rect = CGRect(x: -p.size / 2, y: -p.size * 0.35, width: p.size, height: p.size * 0.70)
                ctx.fill(Path(rect), with: .color(p.color))
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}
