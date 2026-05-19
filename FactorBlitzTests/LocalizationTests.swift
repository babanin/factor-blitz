import XCTest
@testable import FactorBlitz

final class LocalizationTests: XCTestCase {
    private var userDefaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "factorBlitz.localizationTests.\(UUID().uuidString)"
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        userDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    @MainActor
    func testLanguageDefaultsToSystemWhenNoValueIsStored() {
        let store = AppLanguageStore(userDefaults: userDefaults)

        XCTAssertEqual(store.selectedLanguage, .system)
    }

    @MainActor
    func testLanguageSelectionPersists() {
        let store = AppLanguageStore(userDefaults: userDefaults)
        store.selectedLanguage = .uzbekLatin

        let reloadedStore = AppLanguageStore(userDefaults: userDefaults)

        XCTAssertEqual(reloadedStore.selectedLanguage, .uzbekLatin)
    }

    @MainActor
    func testInvalidStoredLanguageFallsBackToSystem() {
        userDefaults.set("de", forKey: AppLanguageStore.storageKey)

        let store = AppLanguageStore(userDefaults: userDefaults)

        XCTAssertEqual(store.selectedLanguage, .system)
    }

    func testLanguageLocaleMappings() {
        XCTAssertNil(AppLanguage.system.locale)
        XCTAssertEqual(AppLanguage.english.locale?.identifier, "en")
        XCTAssertEqual(AppLanguage.russian.locale?.identifier, "ru")
        XCTAssertEqual(AppLanguage.uzbekLatin.locale?.identifier, "uz-Latn")
        XCTAssertEqual(AppLanguage.ukrainian.locale?.identifier, "uk")
    }

    func testGameModeIDsRemainStableForLeaderboardKeys() {
        XCTAssertEqual(GameMode.fullTable.id, "fullTable")
        XCTAssertEqual(GameMode.diagonalOnly.id, "diagonalOnly")
        XCTAssertEqual(GameMode.singleNumber(7).id, "singleNumber-7")
        XCTAssertEqual(GameMode.learningLevel("level-sevens").id, "level-sevens")
    }

    func testDynamicStringsLocalizeWithPlaceholders() {
        XCTAssertEqual(
            GameMode.singleNumber(7).localizedTitle(locale: Locale(identifier: "ru")),
            "Таблица на 7"
        )
        XCTAssertEqual(
            L10n.startTimesTable(7, locale: Locale(identifier: "uz-Latn")),
            "7 karra jadvalini boshlash"
        )
        XCTAssertEqual(
            L10n.leaderboardDetail(
                accuracy: "100%",
                wrongCount: 0,
                locale: Locale(identifier: "uk")
            ),
            "100% точність · помилок: 0"
        )
    }

    func testGameSessionProgressTextLocalizes() {
        let question = ProductQuestion(
            product: 4,
            correctPairs: [MultiplicationPair(leftFactor: 2, rightFactor: 2)]
        )
        let session = GameSession(mode: .fullTable, questions: Array(repeating: question, count: 55))

        XCTAssertEqual(
            session.progressText(locale: Locale(identifier: "en")),
            "1 / 55"
        )
    }
}
