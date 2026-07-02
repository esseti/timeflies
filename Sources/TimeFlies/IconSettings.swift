import Foundation

enum MenuBarStyle: String, CaseIterable, Identifiable, Hashable {
    case emoji, flat

    var id: String { rawValue }

    var label: String {
        switch self {
        case .emoji: return "Emoji"
        case .flat: return "Minimal"
        }
    }
}

struct IconOption: Identifiable, Equatable, Hashable {
    let id: String
    let emoji: String
    let sfSymbol: String
}

enum IconCatalog {
    static let birthdayOptions: [IconOption] = [
        IconOption(id: "cake", emoji: "🎂", sfSymbol: "birthday.cake.fill"),
        IconOption(id: "party", emoji: "🎉", sfSymbol: "party.popper.fill"),
        IconOption(id: "gift", emoji: "🎁", sfSymbol: "gift.fill"),
        IconOption(id: "star", emoji: "⭐️", sfSymbol: "star.fill"),
    ]

    static let dayOptions: [IconOption] = [
        IconOption(id: "clock", emoji: "⏰", sfSymbol: "clock.fill"),
        IconOption(id: "sun", emoji: "☀️", sfSymbol: "sun.max.fill"),
        IconOption(id: "hourglass", emoji: "⏳", sfSymbol: "hourglass"),
        IconOption(id: "moonphase", emoji: "🌗", sfSymbol: "circle.lefthalf.filled"),
    ]
}

enum IconSettingsStore {
    private static let styleKey = "menuBarStyle"
    private static let birthdayIconKey = "birthdayIconId"
    private static let dayIconKey = "dayIconId"

    static var style: MenuBarStyle {
        get { MenuBarStyle(rawValue: UserDefaults.standard.string(forKey: styleKey) ?? "") ?? .emoji }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: styleKey) }
    }

    static var birthdayIcon: IconOption {
        get {
            let id = UserDefaults.standard.string(forKey: birthdayIconKey)
            return IconCatalog.birthdayOptions.first { $0.id == id } ?? IconCatalog.birthdayOptions[0]
        }
        set { UserDefaults.standard.set(newValue.id, forKey: birthdayIconKey) }
    }

    static var dayIcon: IconOption {
        get {
            let id = UserDefaults.standard.string(forKey: dayIconKey)
            return IconCatalog.dayOptions.first { $0.id == id } ?? IconCatalog.dayOptions[0]
        }
        set { UserDefaults.standard.set(newValue.id, forKey: dayIconKey) }
    }
}
