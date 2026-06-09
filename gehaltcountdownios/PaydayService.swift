import Foundation

struct PaydayResponse: Codable {
    let next_payday: String
    let paydays: [String]
    let generated_at: String
}

enum PaydayService {
    static let apiURL = URL(string: "https://gehalt.thedemonlord333.me/api/payday")!

    private static let isoFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = TimeZone(identifier: "Europe/Berlin")
        return f
    }()

    static func fetch() async throws -> (next: Date, upcoming: [Date]) {
        let (data, _) = try await URLSession.shared.data(from: apiURL)
        let response = try JSONDecoder().decode(PaydayResponse.self, from: data)

        guard let next = isoFormatter.date(from: response.next_payday) else {
            throw URLError(.cannotParseResponse)
        }

        let upcoming = response.paydays
            .compactMap { isoFormatter.date(from: $0) }
            .filter { isoFormatter.string(from: $0) != response.next_payday }
            .prefix(6)

        return (next, Array(upcoming))
    }
}
