import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var rotation: Double
    var rotationSpeed: Double
    var velocity: CGSize
    var color: Color
    var size: CGFloat
    var symbol: String
}

struct PaydayCelebrationView: View {
    @State private var pieces: [ConfettiPiece] = []
    @State private var titleScale: CGFloat = 0.3
    @State private var titleOpacity: Double = 0
    @State private var glowRadius: CGFloat = 10
    @State private var running = false

    private let celebrationColors: [Color] = [
        Color(hex: "1DB954"), Color(hex: "5865F2"), Color(hex: "FFFFFF"),
        Color(hex: "FEE75C"), Color(hex: "EB459E"), Color(hex: "57F287")
    ]
    private let symbols = ["€", "💸", "★", "✦", "●", "■", "▲"]

    var body: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()

            ForEach(pieces) { p in
                Text(p.symbol)
                    .font(.system(size: p.size))
                    .foregroundColor(p.color)
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x, y: p.y)
            }

            VStack(spacing: 16) {
                Text("💸")
                    .font(.system(size: 80))
                    .scaleEffect(titleScale)

                Text("ZAHLTAG!")
                    .font(.system(size: 46, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "1DB954"), Color(hex: "5865F2")],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .shadow(color: Color(hex: "1DB954").opacity(0.8), radius: glowRadius)

                Text("Heute ist dein Gehalt fällig!")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Color(hex: "B9BBBE"))
            }
            .scaleEffect(titleScale)
            .opacity(titleOpacity)
        }
        .onAppear { startCelebration() }
    }

    private func startCelebration() {
        guard !running else { return }
        running = true

        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            titleScale = 1.0
            titleOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
            glowRadius = 30
        }

        spawnConfetti()
        animateConfetti()
    }

    private func spawnConfetti() {
        let centerX = UIScreen.main.bounds.width / 2
        let centerY = UIScreen.main.bounds.height / 2
        pieces = (0..<60).map { _ in
            let angle = Double.random(in: 0...(.pi * 2))
            let speed = CGFloat.random(in: 4...12)
            return ConfettiPiece(
                x: centerX, y: centerY,
                rotation: Double.random(in: 0...360),
                rotationSpeed: Double.random(in: -6...6),
                velocity: CGSize(
                    width: cos(angle) * speed,
                    height: sin(angle) * speed
                ),
                color: celebrationColors.randomElement()!,
                size: CGFloat.random(in: 10...22),
                symbol: symbols.randomElement()!
            )
        }
    }

    private func animateConfetti() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { t in
            for i in pieces.indices {
                pieces[i].x += pieces[i].velocity.width
                pieces[i].y += pieces[i].velocity.height
                pieces[i].velocity.height += 0.18
                pieces[i].rotation += pieces[i].rotationSpeed
            }
            let bounds = UIScreen.main.bounds
            if pieces.allSatisfy({ $0.y > bounds.height + 60 }) {
                t.invalidate()
            }
        }
    }
}

#Preview {
    PaydayCelebrationView()
        .background(Color(hex: "1E2024"))
}
