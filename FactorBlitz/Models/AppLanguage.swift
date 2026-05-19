import Combine
import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case russian = "ru"
    case uzbekLatin = "uz-Latn"
    case ukrainian = "uk"

    var id: String {
        rawValue
    }

    var locale: Locale? {
        switch self {
        case .system:
            return nil
        case .english, .russian, .ukrainian:
            return Locale(identifier: rawValue)
        case .uzbekLatin:
            return Locale(languageCode: .uzbek, script: .latin)
        }
    }

    var displayName: String {
        switch self {
        case .system:
            return "System"
        case .english:
            return "English"
        case .russian:
            return "Русский"
        case .uzbekLatin:
            return "O'zbekcha"
        case .ukrainian:
            return "Українська"
        }
    }
}

@MainActor
final class AppLanguageStore: ObservableObject {
    static let storageKey = "factorBlitz.appLanguage"

    @Published var selectedLanguage: AppLanguage {
        didSet {
            userDefaults.set(selectedLanguage.rawValue, forKey: Self.storageKey)
        }
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults

        if
            let rawValue = userDefaults.string(forKey: Self.storageKey),
            let language = AppLanguage(rawValue: rawValue)
        {
            self.selectedLanguage = language
        } else {
            self.selectedLanguage = .system
        }
    }

    var selectedLocale: Locale {
        selectedLanguage.locale ?? .autoupdatingCurrent
    }
}
