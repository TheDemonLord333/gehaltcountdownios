import Foundation

struct PaydayCalculator {

    static func easterDate(year: Int) -> Date {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day
        return Calendar.current.date(from: comps)!
    }

    static func germanHolidays(year: Int) -> Set<Date> {
        var holidays = Set<Date>()
        let cal = Calendar.current

        func d(_ day: Int, _ month: Int) -> Date {
            var c = DateComponents()
            c.year = year; c.month = month; c.day = day
            return cal.startOfDay(for: cal.date(from: c)!)
        }

        holidays.insert(d(1, 1))
        holidays.insert(d(1, 5))
        holidays.insert(d(3, 10))
        holidays.insert(d(25, 12))
        holidays.insert(d(26, 12))

        let easter = cal.startOfDay(for: easterDate(year: year))
        holidays.insert(cal.date(byAdding: .day, value: -2, to: easter)!)
        holidays.insert(cal.date(byAdding: .day, value: 1, to: easter)!)
        holidays.insert(cal.date(byAdding: .day, value: 39, to: easter)!)
        holidays.insert(cal.date(byAdding: .day, value: 50, to: easter)!)

        return holidays
    }

    static func isWorkday(_ date: Date, holidays: Set<Date>) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        if weekday == 1 || weekday == 7 { return false }
        return !holidays.contains(Calendar.current.startOfDay(for: date))
    }

    static func nthWorkday(n: Int, month: Int, year: Int) -> Date? {
        let cal = Calendar.current
        let holidays = germanHolidays(year: year)
        var comps = DateComponents()
        comps.year = year; comps.month = month
        guard let firstDay = cal.date(from: comps),
              let range = cal.range(of: .day, in: .month, for: firstDay) else { return nil }
        var count = 0
        for day in range {
            comps.day = day
            let date = cal.date(from: comps)!
            if isWorkday(date, holidays: holidays) {
                count += 1
                if count == n { return date }
            }
        }
        return nil
    }

    static func nextPaydays(from date: Date = Date(), count: Int = 3) -> [Date] {
        let cal = Calendar.current
        var result: [Date] = []
        var year = cal.component(.year, from: date)
        var month = cal.component(.month, from: date)
        let today = cal.startOfDay(for: date)
        var guard_count = 0
        while result.count < count && guard_count < 24 {
            if let payday = nthWorkday(n: 7, month: month, year: year) {
                if cal.startOfDay(for: payday) >= today { result.append(payday) }
            }
            month += 1
            if month > 12 { month = 1; year += 1 }
            guard_count += 1
        }
        return result
    }

    static func previousPayday(from date: Date = Date()) -> Date {
        let cal = Calendar.current
        var year = cal.component(.year, from: date)
        var month = cal.component(.month, from: date)
        let today = cal.startOfDay(for: date)
        if let payday = nthWorkday(n: 7, month: month, year: year),
           cal.startOfDay(for: payday) < today {
            return payday
        }
        month -= 1
        if month < 1 { month = 12; year -= 1 }
        return nthWorkday(n: 7, month: month, year: year) ?? cal.date(byAdding: .month, value: -1, to: date)!
    }

    static func isPayday(_ date: Date = Date()) -> Bool {
        let cal = Calendar.current
        let today = cal.startOfDay(for: date)
        let year = cal.component(.year, from: date)
        let month = cal.component(.month, from: date)
        if let payday = nthWorkday(n: 7, month: month, year: year) {
            return cal.startOfDay(for: payday) == today
        }
        return false
    }
}
