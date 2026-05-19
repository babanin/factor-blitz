import Foundation

struct ProductPerformance: Equatable, Identifiable {
    let product: Int
    var wrongCount: Int
    var elapsedTime: TimeInterval

    var id: Int {
        product
    }
}

struct GameResult: Equatable {
    let mode: GameMode
    let completedQuestions: Int
    let correctCount: Int
    let wrongCount: Int
    let elapsedTime: TimeInterval
    let productPerformance: [ProductPerformance]

    init(
        mode: GameMode,
        completedQuestions: Int,
        correctCount: Int,
        wrongCount: Int,
        elapsedTime: TimeInterval,
        productPerformance: [ProductPerformance] = []
    ) {
        self.mode = mode
        self.completedQuestions = completedQuestions
        self.correctCount = correctCount
        self.wrongCount = wrongCount
        self.elapsedTime = elapsedTime
        self.productPerformance = productPerformance
    }

    var accuracy: Double {
        let totalAttempts = correctCount + wrongCount
        guard totalAttempts > 0 else { return 0 }
        return Double(correctCount) / Double(totalAttempts)
    }

    var earnedStars: Int {
        if accuracy >= 0.9 {
            return 3
        }

        if accuracy >= 0.75 {
            return 2
        }

        return 1
    }

    var sortedProductPerformance: [ProductPerformance] {
        productPerformance.sorted { lhs, rhs in
            if lhs.wrongCount != rhs.wrongCount {
                return lhs.wrongCount > rhs.wrongCount
            }

            if lhs.elapsedTime != rhs.elapsedTime {
                return lhs.elapsedTime > rhs.elapsedTime
            }

            return lhs.product < rhs.product
        }
    }

    var productPerformanceWithErrors: [ProductPerformance] {
        sortedProductPerformance.filter { $0.wrongCount > 0 }
    }

    var productPerformanceWithoutErrors: [ProductPerformance] {
        sortedProductPerformance.filter { $0.wrongCount == 0 }
    }
}
