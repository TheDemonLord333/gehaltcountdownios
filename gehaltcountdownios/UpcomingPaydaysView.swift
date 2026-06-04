import SwiftUI

private enum AppColorU {
    static let surface  = Color(hex: "2F3136")
    static let green    = Color(hex: "1DB954")
    static let blurple  = Color(hex: "5865F2")
    static let textMuted = Color(hex: "B9BBBE")
}

struct UpcomingPaydaysView: View {
    let paydays: [Date]

    private let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, dd. MMM"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Nächste Zahltage")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppColorU.textMuted)
                    .tracking(1.5)
                    .textCase(.uppercase)
                Spacer()
                Text("6 Monate")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(AppColorU.blurple)
            }

            VStack(spacing: 8) {
                ForEach(Array(paydays.enumerated()), id: \.offset) { index, date in
                    PaydayRow(date: date, index: index,
                              dayFormatter: dayFormatter,
                              monthFormatter: monthFormatter)
                }
            }
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppColorU.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(AppColorU.green.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

private struct PaydayRow: View {
    let date: Date
    let index: Int
    let dayFormatter: DateFormatter
    let monthFormatter: DateFormatter

    @State private var appeared = false

    private var accentColor: Color {
        index % 2 == 0 ? AppColorU.green : AppColorU.blurple
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.15))
                    .frame(width: 36, height: 36)
                Text("💰")
                    .font(.system(size: 16))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(dayFormatter.string(from: date).capitalized)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(monthFormatter.string(from: date).capitalized)
                    .font(.system(size: 12))
                    .foregroundColor(AppColorU.textMuted)
            }

            Spacer()

            Text(daysUntilLabel)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(accentColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(accentColor.opacity(0.12))
                )
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.03))
        )
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : -20)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)
                .delay(Double(index) * 0.07)) {
                appeared = true
            }
        }
    }

    private var daysUntilLabel: String {
        let diff = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        if diff == 0 { return "heute" }
        if diff == 1 { return "morgen" }
        return "in \(diff)d"
    }
}

#Preview {
    UpcomingPaydaysView(paydays: PaydayCalculator.nextPaydays(from: Date(), count: 7).dropFirst().prefix(6).map { $0 })
        .padding()
        .background(Color(hex: "1E2024"))
}
