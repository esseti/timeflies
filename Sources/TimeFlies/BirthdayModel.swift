import Foundation

struct BirthdayProgress {
    let daysElapsed: Int
    let totalDays: Int
    let percent: Double
}

enum BirthdayStore {
    private static let key = "birthDate"

    static var birthDate: Date? {
        get { UserDefaults.standard.object(forKey: key) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}

enum TimeFliesCalculator {
    static func birthdayProgress(birthDate: Date, now: Date = Date()) -> BirthdayProgress {
        let cal = Calendar.current
        var comps = cal.dateComponents([.month, .day], from: birthDate)
        let thisYear = cal.component(.year, from: now)
        comps.year = thisYear
        let thisYearBirthday = cal.date(from: comps) ?? now

        let lastBirthday: Date
        let nextBirthday: Date
        if thisYearBirthday > now {
            nextBirthday = thisYearBirthday
            comps.year = thisYear - 1
            lastBirthday = cal.date(from: comps) ?? now
        } else {
            lastBirthday = thisYearBirthday
            comps.year = thisYear + 1
            nextBirthday = cal.date(from: comps) ?? now
        }

        let totalDays = cal.dateComponents([.day], from: lastBirthday, to: nextBirthday).day ?? 365
        let daysElapsed = cal.dateComponents([.day], from: lastBirthday, to: now).day ?? 0

        let totalSeconds = nextBirthday.timeIntervalSince(lastBirthday)
        let elapsedSeconds = now.timeIntervalSince(lastBirthday)
        let percent = totalSeconds > 0 ? elapsedSeconds / totalSeconds : 0

        return BirthdayProgress(
            daysElapsed: min(max(daysElapsed, 0), totalDays),
            totalDays: totalDays,
            percent: min(max(percent, 0), 1)
        )
    }

    static func dayProgress(now: Date = Date()) -> Double {
        let cal = Calendar.current
        let startOfDay = cal.startOfDay(for: now)
        guard let endOfDay = cal.date(byAdding: .day, value: 1, to: startOfDay) else { return 0 }
        let total = endOfDay.timeIntervalSince(startOfDay)
        let elapsed = now.timeIntervalSince(startOfDay)
        return min(max(elapsed / total, 0), 1)
    }
}
