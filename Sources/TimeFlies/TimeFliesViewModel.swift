import Foundation
import Combine

final class TimeFliesViewModel: ObservableObject {
    @Published var birthdayProgress = BirthdayProgress(daysElapsed: 0, totalDays: 365, percent: 0)
    @Published var dayProgress: Double = 0
    @Published var currentHour: Int = 0

    var birthDate: Date? {
        get { BirthdayStore.birthDate }
        set {
            BirthdayStore.birthDate = newValue
            refresh()
        }
    }

    private var timer: Timer?

    init() {
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    func refresh() {
        let now = Date()
        dayProgress = TimeFliesCalculator.dayProgress(now: now)
        currentHour = Calendar.current.component(.hour, from: now)
        if let bd = birthDate {
            birthdayProgress = TimeFliesCalculator.birthdayProgress(birthDate: bd, now: now)
        }
    }

    var menuBarTitle: String {
        guard birthDate != nil else { return "🎂 imposta data" }
        let bday = Int(birthdayProgress.percent * 100)
        let day = Int(dayProgress * 100)
        return "🎂\(bday)%  ⏰\(day)%"
    }
}
