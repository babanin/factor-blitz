import Foundation

struct LeaderboardEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let modeID: String
    let modeTitle: String
    let playerName: String
    let elapsedTime: TimeInterval
    let accuracy: Double
    let wrongCount: Int
    let completedQuestions: Int
    let completedAt: Date

    init(
        id: UUID = UUID(),
        modeID: String,
        modeTitle: String,
        playerName: String,
        elapsedTime: TimeInterval,
        accuracy: Double,
        wrongCount: Int,
        completedQuestions: Int,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.modeID = modeID
        self.modeTitle = modeTitle
        self.playerName = playerName
        self.elapsedTime = elapsedTime
        self.accuracy = accuracy
        self.wrongCount = wrongCount
        self.completedQuestions = completedQuestions
        self.completedAt = completedAt
    }
}
