import Foundation

struct AnswerOption: Identifiable, Hashable {
    let id = UUID()
    let pair: MultiplicationPair
    let isCorrect: Bool
}
