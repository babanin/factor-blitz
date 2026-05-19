import Combine
import Foundation

@MainActor
final class LeaderboardStore: ObservableObject {
    static let profileStorageKey = "factorBlitz.playerProfile"
    static let leaderboardsStorageKey = "factorBlitz.leaderboards"
    static let maxEntriesPerMode = 10

    @Published private(set) var profile: PlayerProfile
    @Published private(set) var leaderboards: [String: [LeaderboardEntry]]

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.profile = Self.loadProfile(from: userDefaults)
        self.leaderboards = Self.loadLeaderboards(from: userDefaults)
    }

    func updateProfile(name: String) {
        profile = PlayerProfile.normalized(name: name)
        saveProfile()
    }

    @discardableResult
    func saveResult(_ result: GameResult) -> LeaderboardEntry? {
        guard profile.isComplete else { return nil }

        let entry = LeaderboardEntry(
            modeID: result.mode.id,
            modeTitle: result.mode.localizedTitle(locale: Locale(identifier: "en")),
            playerName: profile.name,
            elapsedTime: result.elapsedTime,
            accuracy: result.accuracy,
            wrongCount: result.wrongCount,
            completedQuestions: result.completedQuestions
        )

        var entries = leaderboards[result.mode.id, default: []]
        entries.append(entry)
        leaderboards[result.mode.id] = Self.sorted(entries).prefix(Self.maxEntriesPerMode).map { $0 }
        saveLeaderboards()

        return entry
    }

    func entries(for mode: GameMode) -> [LeaderboardEntry] {
        leaderboards[mode.id, default: []]
    }

    static func sorted(_ entries: [LeaderboardEntry]) -> [LeaderboardEntry] {
        entries.sorted { lhs, rhs in
            if lhs.accuracy != rhs.accuracy {
                return lhs.accuracy > rhs.accuracy
            }

            if lhs.elapsedTime != rhs.elapsedTime {
                return lhs.elapsedTime < rhs.elapsedTime
            }

            if lhs.wrongCount != rhs.wrongCount {
                return lhs.wrongCount < rhs.wrongCount
            }

            return lhs.completedAt < rhs.completedAt
        }
    }

    private func saveProfile() {
        guard let data = try? encoder.encode(profile) else { return }
        userDefaults.set(data, forKey: Self.profileStorageKey)
    }

    private func saveLeaderboards() {
        guard let data = try? encoder.encode(leaderboards) else { return }
        userDefaults.set(data, forKey: Self.leaderboardsStorageKey)
    }

    private static func loadProfile(from userDefaults: UserDefaults) -> PlayerProfile {
        guard
            let data = userDefaults.data(forKey: profileStorageKey),
            let profile = try? JSONDecoder().decode(PlayerProfile.self, from: data)
        else {
            return PlayerProfile()
        }

        return profile
    }

    private static func loadLeaderboards(from userDefaults: UserDefaults) -> [String: [LeaderboardEntry]] {
        guard
            let data = userDefaults.data(forKey: leaderboardsStorageKey),
            let leaderboards = try? JSONDecoder().decode([String: [LeaderboardEntry]].self, from: data)
        else {
            return [:]
        }

        return leaderboards.mapValues(Self.sorted)
    }
}

struct LearningLevelProgress: Codable, Equatable {
    var bestStars: Int
    var bestAccuracy: Double
    var bestTime: TimeInterval?
    var bestWrongCount: Int?
    var completions: Int

    static let empty = LearningLevelProgress(
        bestStars: 0,
        bestAccuracy: 0,
        bestTime: nil,
        bestWrongCount: nil,
        completions: 0
    )
}

@MainActor
final class LearningProgressStore: ObservableObject {
    static let storageKey = "factorBlitz.learningProgress"

    @Published private(set) var progressByPlayer: [String: [String: LearningLevelProgress]]

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.progressByPlayer = Self.loadProgress(from: userDefaults)
    }

    func progress(for level: LearningLevel, playerName: String) -> LearningLevelProgress {
        progressByPlayer[playerKey(for: playerName)]?[level.id] ?? .empty
    }

    func isUnlocked(_ level: LearningLevel, playerName: String) -> Bool {
        guard level.sequenceIndex > 0 else { return true }
        let previousLevel = LearningLevel.all[level.sequenceIndex - 1]
        return progress(for: previousLevel, playerName: playerName).bestStars >= 3
    }

    @discardableResult
    func saveResult(_ result: GameResult, playerName: String) -> LearningLevelProgress? {
        guard let level = result.mode.learningLevel else { return nil }

        let playerKey = playerKey(for: playerName)
        guard !playerKey.isEmpty else { return nil }

        var playerProgress = progressByPlayer[playerKey, default: [:]]
        var levelProgress = playerProgress[level.id] ?? .empty
        levelProgress.completions += 1
        levelProgress.bestStars = max(levelProgress.bestStars, result.earnedStars)
        levelProgress.bestAccuracy = max(levelProgress.bestAccuracy, result.accuracy)

        if let bestTime = levelProgress.bestTime {
            levelProgress.bestTime = min(bestTime, result.elapsedTime)
        } else {
            levelProgress.bestTime = result.elapsedTime
        }

        if let bestWrongCount = levelProgress.bestWrongCount {
            levelProgress.bestWrongCount = min(bestWrongCount, result.wrongCount)
        } else {
            levelProgress.bestWrongCount = result.wrongCount
        }

        playerProgress[level.id] = levelProgress
        progressByPlayer[playerKey] = playerProgress
        saveProgress()

        return levelProgress
    }

    private func playerKey(for name: String) -> String {
        PlayerProfile.normalized(name: name)
            .name
            .lowercased()
    }

    private func saveProgress() {
        guard let data = try? encoder.encode(progressByPlayer) else { return }
        userDefaults.set(data, forKey: Self.storageKey)
    }

    private static func loadProgress(from userDefaults: UserDefaults) -> [String: [String: LearningLevelProgress]] {
        guard
            let data = userDefaults.data(forKey: storageKey),
            let progress = try? JSONDecoder().decode([String: [String: LearningLevelProgress]].self, from: data)
        else {
            return [:]
        }

        return progress
    }
}
