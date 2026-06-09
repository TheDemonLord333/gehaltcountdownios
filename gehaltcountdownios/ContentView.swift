import SwiftUI
import UIKit

// MARK: - Design Tokens
private enum AppColor {
    static let background   = Color(hex: "1E2024")
    static let surface      = Color(hex: "2F3136")
    static let surfaceAlt   = Color(hex: "36393F")
    static let green        = Color(hex: "1DB954")
    static let blurple      = Color(hex: "5865F2")
    static let textPrimary  = Color.white
    static let textMuted    = Color(hex: "B9BBBE")
}

// MARK: - Countdown Unit Card
private struct UnitCard: View {
    let value: Int
    let label: String
    let color: Color

    @State private var bouncing = false

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppColor.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: color.opacity(0.15), radius: 8)

                Text(String(format: "%02d", value))
                    .font(.system(size: 38, weight: .black, design: .monospaced))
                    .foregroundColor(color)
                    .scaleEffect(bouncing ? 1.06 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: bouncing)
            }
            .frame(width: 78, height: 78)

            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(AppColor.textMuted)
                .tracking(1.5)
                .textCase(.uppercase)
        }
        .onChange(of: value) {
            bouncing = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { bouncing = false }
        }
    }
}

// MARK: - Progress Bar
private struct PaydayProgressBar: View {
    let progress: Double
    @State private var shimmer: CGFloat = -1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Fortschritt")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppColor.textMuted)
                    .tracking(1.2)
                    .textCase(.uppercase)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(AppColor.green)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColor.surface)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [AppColor.blurple, AppColor.green],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(8, geo.size.width * CGFloat(progress)), height: 8)
                        .overlay(
                            GeometryReader { bar in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            colors: [.clear, .white.opacity(0.35), .clear],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: 40)
                                    .offset(x: shimmer * bar.size.width)
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
                }
            }
            .frame(height: 8)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) {
                shimmer = 1.2
            }
        }
    }
}

// MARK: - Header Logo
private struct AppHeader: View {
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(AppColor.green.opacity(0.12))
                    .frame(width: 72, height: 72)
                    .scaleEffect(pulse ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: pulse)

                Circle()
                    .fill(AppColor.green.opacity(0.18))
                    .frame(width: 56, height: 56)

                Text("💰")
                    .font(.system(size: 30))
            }
            .onAppear { pulse = true }

            Text("GEHALT COUNTDOWN")
                .font(.system(size: 13, weight: .black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AppColor.green, AppColor.blurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .tracking(3)
        }
    }
}

// MARK: - Main Content View
struct ContentView: View {
    @State private var vm = CountdownViewModel()
    @State private var showCelebration = false
    @State private var cardAppear = false

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            IdleParticleView()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    AppHeader()
                        .padding(.top, 28)

                    // Payday date card
                    VStack(spacing: 10) {
                        Text("Nächster Zahltag")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppColor.textMuted)
                            .tracking(1.5)
                            .textCase(.uppercase)

                        Text(vm.formattedNextPayday)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(AppColor.textPrimary)

                        Text("7. Werktag · ohne Feiertage")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.textMuted)
                    }
                    .padding(.vertical, 18)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColor.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(AppColor.blurple.opacity(0.25), lineWidth: 1)
                            )
                    )
                    .opacity(cardAppear ? 1 : 0)
                    .offset(y: cardAppear ? 0 : 20)

                    // Countdown grid
                    HStack(spacing: 10) {
                        UnitCard(value: vm.days,    label: "Tage",    color: AppColor.green)
                        UnitCard(value: vm.hours,   label: "Std",     color: AppColor.blurple)
                        UnitCard(value: vm.minutes, label: "Min",     color: AppColor.green)
                        UnitCard(value: vm.seconds, label: "Sek",     color: AppColor.blurple)
                    }
                    .opacity(cardAppear ? 1 : 0)
                    .offset(y: cardAppear ? 0 : 30)

                    // Progress
                    PaydayProgressBar(progress: vm.progress)
                        .padding(.horizontal, 4)
                        .opacity(cardAppear ? 1 : 0)
                        .offset(y: cardAppear ? 0 : 40)

                    // Waveform decoration
                    WaveformView(color: AppColor.blurple.opacity(0.4))
                        .frame(height: 32)
                        .padding(.horizontal, 20)
                        .opacity(cardAppear ? 1 : 0)

                    // Upcoming paydays list
                    UpcomingPaydaysView(paydays: vm.upcomingPaydays)
                        .opacity(cardAppear ? 1 : 0)
                        .offset(y: cardAppear ? 0 : 50)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
            }

            if vm.isPayday || showCelebration {
                PaydayCelebrationView()
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { withAnimation { showCelebration = false } }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.15)) {
                cardAppear = true
            }
        }
        .task(id: "refresh") {
            // Refresh when coming to foreground
            for await _ in NotificationCenter.default.notifications(named: UIApplication.willEnterForegroundNotification) {
                await vm.loadPaydays()
            }
        }
        .onChange(of: vm.isPayday) { _, isPayday in
            if isPayday { withAnimation { showCelebration = true } }
        }
    }
}

#Preview {
    ContentView()
}
