import Foundation
import Observation

@MainActor
@Observable
final class CountdownViewModel {
    var days: Int = 0
    var hours: Int = 0
    var minutes: Int = 0
    var seconds: Int = 0
    var nextPayday: Date?
    var upcomingPaydays: [Date] = []
    var isPayday: Bool = false
    var progress: Double = 0.0
    var isLoading: Bool = true

    nonisolated(unsafe) private var timer: Timer?

    init() {
        Task { await loadPaydays() }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.tick() }
        }
    }

    // Fetch from API, fall back to local calculator on error
    func loadPaydays() async {
        isLoading = true
        do {
            let (next, upcoming) = try await PaydayService.fetch()
            nextPayday = next
            upcomingPaydays = upcoming
        } catch {
            let local = PaydayCalculator.nextPaydays(from: Date(), count: 7)
            nextPayday = local.first
            upcomingPaydays = Array(local.dropFirst().prefix(6))
        }
        isLoading = false
        tick()
    }

    private func tick() {
        guard let next = nextPayday else { return }
        let now = Date()
        let cal = Calendar.current

        let today = cal.startOfDay(for: now)
        isPayday = cal.startOfDay(for: next) == today

        let diff = cal.dateComponents([.day, .hour, .minute, .second], from: now, to: next)
        days    = max(0, diff.day ?? 0)
        hours   = max(0, diff.hour ?? 0)
        minutes = max(0, diff.minute ?? 0)
        seconds = max(0, diff.second ?? 0)

        let prev = PaydayCalculator.previousPayday(from: now)
        let total = next.timeIntervalSince(prev)
        let elapsed = now.timeIntervalSince(prev)
        progress = total > 0 ? min(1.0, max(0.0, elapsed / total)) : 0.0
    }

    var formattedNextPayday: String {
        guard let date = nextPayday else { return isLoading ? "Lade…" : "" }
        let f = DateFormatter()
        f.dateFormat = "dd. MMMM yyyy"
        f.locale = Locale(identifier: "de_DE")
        return f.string(from: date)
    }

    deinit { timer?.invalidate() }
}
