import SwiftUI
import Combine

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: CGFloat
}

struct ParticleBackgroundView: View {
    @State private var particles: [Particle] = []
    let particleCount = 25
    let timer = Timer.publish(every: 1/30, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                for particle in particles {
                    let rect = CGRect(
                        x: particle.x,
                        y: particle.y,
                        width: particle.size,
                        height: particle.size
                    )
                    let path = Path(ellipseIn: rect)
                    context.fill(
                        path,
                        with: .color(Color.neonCyan.opacity(particle.opacity))
                    )
                }
            }
            .onReceive(timer) { _ in
                updateParticles(in: geometry.size)
            }
            .onAppear {
                initializeParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func initializeParticles(in size: CGSize) {
        particles = (0..<particleCount).map { _ in
            Particle(
                x: CGFloat.random(in: 0...max(1, size.width)),
                y: CGFloat.random(in: 0...max(1, size.height)),
                size: CGFloat.random(in: 2...6),
                opacity: Double.random(in: 0.1...0.4),
                speed: CGFloat.random(in: 0.5...1.5)
            )
        }
    }

    private func updateParticles(in size: CGSize) {
        for index in particles.indices {
            particles[index].y -= particles[index].speed
            if particles[index].y < -20 {
                particles[index].y = size.height + 20
                particles[index].x = CGFloat.random(in: 0...size.width)
            }
            let flicker = sin(Date().timeIntervalSince1970 * Double(particles[index].speed) * 3) * 0.15
            particles[index].opacity = max(0.05, min(0.45, 0.25 + flicker))
        }
    }
}
