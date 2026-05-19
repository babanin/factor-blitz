import XCTest
@testable import FactorBlitz

final class LeaderboardStoreTests: XCTestCase {
    private var userDefaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "factorBlitz.tests.\(UUID().uuidString)"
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
    func testRankingPrioritizesAccuracyThenTimeThenWrongAnswersThenDate() {
        let now = Date()
        let entries = [
            entry(playerName: "Accurate", accuracy: 0.9, elapsedTime: 20, wrongCount: 1, completedAt: now),
            entry(playerName: "Wrong", accuracy: 1, elapsedTime: 30, wrongCount: 0, completedAt: now),
            entry(playerName: "Fast", accuracy: 1, elapsedTime: 25, wrongCount: 2, completedAt: now),
            entry(playerName: "Late", accuracy: 1, elapsedTime: 25, wrongCount: 1, completedAt: now.addingTimeInterval(10)),
            entry(playerName: "Early", accuracy: 1, elapsedTime: 25, wrongCount: 1, completedAt: now)
        ]

        let sorted = LeaderboardStore.sorted(entries)

        XCTAssertEqual(sorted.map(\.playerName), ["Early", "Late", "Fast", "Wrong", "Accurate"])
    }

    @MainActor
    func testSavingResultKeepsTopTenEntriesPerMode() {
        let store = LeaderboardStore(userDefaults: userDefaults)
        store.updateProfile(name: "Ada")

        for index in 0..<12 {
            _ = store.saveResult(result(mode: .fullTable, elapsedTime: TimeInterval(100 - index)))
        }

        let entries = store.entries(for: .fullTable)

        XCTAssertEqual(entries.count, 10)
        XCTAssertEqual(entries.first?.elapsedTime, 89)
        XCTAssertEqual(entries.last?.elapsedTime, 98)
    }

    @MainActor
    func testSingleNumberLeaderboardsAreSeparate() {
        let store = LeaderboardStore(userDefaults: userDefaults)
        store.updateProfile(name: "Grace")

        _ = store.saveResult(result(mode: .singleNumber(7), elapsedTime: 12))
        _ = store.saveResult(result(mode: .singleNumber(8), elapsedTime: 10))

        XCTAssertEqual(store.entries(for: .singleNumber(7)).count, 1)
        XCTAssertEqual(store.entries(for: .singleNumber(8)).count, 1)
        XCTAssertEqual(store.entries(for: .singleNumber(7)).first?.modeID, "singleNumber-7")
        XCTAssertEqual(store.entries(for: .singleNumber(8)).first?.modeID, "singleNumber-8")
    }

    @MainActor
    func testProfileAndLeaderboardsPersist() {
        let store = LeaderboardStore(userDefaults: userDefaults)
        store.updateProfile(name: "  Katherine  ")
        _ = store.saveResult(result(mode: .diagonalOnly, elapsedTime: 9))

        let reloadedStore = LeaderboardStore(userDefaults: userDefaults)

        XCTAssertEqual(reloadedStore.profile, PlayerProfile(name: "Katherine"))
        XCTAssertEqual(reloadedStore.entries(for: .diagonalOnly).count, 1)
        XCTAssertEqual(reloadedStore.entries(for: .diagonalOnly).first?.playerName, "Katherine")
    }

    @MainActor
    func testMissingOrCorruptStorageFallsBackToDefaults() {
        userDefaults.set(Data("not json".utf8), forKey: LeaderboardStore.profileStorageKey)
        userDefaults.set(Data("not json".utf8), forKey: LeaderboardStore.leaderboardsStorageKey)

        let store = LeaderboardStore(userDefaults: userDefaults)

        XCTAssertEqual(store.profile, PlayerProfile())
        XCTAssertTrue(store.entries(for: .fullTable).isEmpty)
    }

    @MainActor
    func testResultIsNotSavedWithoutCompleteProfile() {
        let store = LeaderboardStore(userDefaults: userDefaults)
        store.updateProfile(name: "   ")

        let savedEntry = store.saveResult(result(mode: .fullTable, elapsedTime: 10))

        XCTAssertNil(savedEntry)
        XCTAssertTrue(store.entries(for: .fullTable).isEmpty)
    }

    @MainActor
    func testLearningProgressUnlocksFirstLevelOnlyByDefault() {
        let store = LearningProgressStore(userDefaults: userDefaults)

        XCTAssertTrue(store.isUnlocked(LearningLevel.all[0], playerName: "Ada"))
        XCTAssertFalse(store.isUnlocked(LearningLevel.all[1], playerName: "Ada"))
    }

    @MainActor
    func testThreeStarsUnlocksNextLearningLevel() {
        let store = LearningProgressStore(userDefaults: userDefaults)
        let firstLevel = LearningLevel.all[0]
        let secondLevel = LearningLevel.all[1]

        _ = store.saveResult(
            GameResult(
                mode: firstLevel.mode,
                completedQuestions: 10,
                correctCount: 10,
                wrongCount: 1,
                elapsedTime: 20
            ),
            playerName: "Ada"
        )

        XCTAssertEqual(store.progress(for: firstLevel, playerName: "Ada").bestStars, 3)
        XCTAssertTrue(store.isUnlocked(secondLevel, playerName: "Ada"))
    }

    @MainActor
    func testLowerStarLearningProgressDoesNotUnlockNextLevel() {
        let store = LearningProgressStore(userDefaults: userDefaults)
        let firstLevel = LearningLevel.all[0]

        _ = store.saveResult(
            GameResult(
                mode: firstLevel.mode,
                completedQuestions: 10,
                correctCount: 7,
                wrongCount: 3,
                elapsedTime: 20
            ),
            playerName: "Ada"
        )

        XCTAssertEqual(store.progress(for: firstLevel, playerName: "Ada").bestStars, 1)
        XCTAssertFalse(store.isUnlocked(LearningLevel.all[1], playerName: "Ada"))
    }

    @MainActor
    func testLearningProgressPersistsPerPlayerName() {
        let store = LearningProgressStore(userDefaults: userDefaults)
        let firstLevel = LearningLevel.all[0]

        _ = store.saveResult(
            GameResult(
                mode: firstLevel.mode,
                completedQuestions: 10,
                correctCount: 10,
                wrongCount: 0,
                elapsedTime: 30
            ),
            playerName: "Ada"
        )

        let reloadedStore = LearningProgressStore(userDefaults: userDefaults)

        XCTAssertEqual(reloadedStore.progress(for: firstLevel, playerName: " ada ").bestStars, 3)
        XCTAssertEqual(reloadedStore.progress(for: firstLevel, playerName: "Grace").bestStars, 0)
    }

    private func entry(
        playerName: String,
        accuracy: Double,
        elapsedTime: TimeInterval,
        wrongCount: Int,
        completedAt: Date
    ) -> LeaderboardEntry {
        return LeaderboardEntry(
            modeID: GameMode.fullTable.id,
            modeTitle: GameMode.fullTable.title,
            playerName: playerName,
            elapsedTime: elapsedTime,
            accuracy: accuracy,
            wrongCount: wrongCount,
            completedQuestions: 10,
            completedAt: completedAt
        )
    }

    private func result(mode: GameMode, elapsedTime: TimeInterval) -> GameResult {
        GameResult(
            mode: mode,
            completedQuestions: 10,
            correctCount: 10,
            wrongCount: 0,
            elapsedTime: elapsedTime
        )
    }

}
