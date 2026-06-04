import SwiftUI

struct FloatingParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var symbol: String
    var size: CGFloat
    var opacity: Double
    var speed: Double
    var rotation: Double
    var color: Color
}

struct IdleParticleView: View {
    @State private var particles: [FloatingParticle] = []
    @State private var tick: Double = 0

    private let symbols = ["♩", "♪", "♫", "♬", "€", "✦", "·"]
    private let colors: [Color] = [
        Color(hex: "1DB954"), Color(hex: "5865F2"),
        Color(hex: "B9BBBE"), Color(hex: "1DB954")
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Text(p.symbol)
                        .font(.system(size: p.size))
                        .foregroundColor(p.color.opacity(p.opacity))
                        .rotationEffect(.degrees(p.rotation))
                        .position(x: p.x, y: p.y)
                }
            }
            .onAppear {
                spawnParticles(in: geo.size)
                startAnimation(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func spawnParticles(in size: CGSize) {
        particles = (0..<18).map { _ in
            FloatingParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                symbol: symbols.randomElement()!,
                size: CGFloat.random(in: 10...22),
                opacity: Double.random(in: 0.08...0.25),
                speed: Double.random(in: 18...45),
                rotation: Double.random(in: -30...30),
                color: colors.randomElement()!
            )
        }
    }

    private func startAnimation(in size: CGSize) {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in particles.indices {
                particles[i].y -= CGFloat(particles[i].speed * 0.05)
                particles[i].x += CGFloat(sin(tick + Double(i)) * 0.4)
                particles[i].rotation += 0.3
                if particles[i].y < -30 {
                    particles[i].y = size.height + 30
                    particles[i].x = CGFloat.random(in: 0...size.width)
                }
            }
            tick += 0.05
        }
    }
}

struct WaveformView: View {
    @State private var phase: Double = 0
    let barCount = 20
    let color: Color

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<barCount, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: 4, height: barHeight(for: i))
                    .animation(.easeInOut(duration: 0.4).repeatForever(), value: phase)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
        }
    }

    private func barHeight(for index: Int) -> CGFloat {
        let angle = Double(index) / Double(barCount) * .pi * 2 + phase
        return CGFloat(abs(sin(angle)) * 22 + 4)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
