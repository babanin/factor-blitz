import Foundation

struct GameSession {
    let mode: GameMode
    let questions: [ProductQuestion]
    var currentQuestionIndex: Int
    var correctCount: Int
    var wrongCount: Int
    var selectedCorrectPairKeys: Set<String>
    var productPerformance: [ProductPerformance]
    var currentQuestionStartTime: Date
    let startTime: Date
    var endTime: Date?

    init(mode: GameMode, questions: [ProductQuestion], startTime: Date = Date()) {
        self.mode = mode
        self.questions = questions
        self.currentQuestionIndex = 0
        self.correctCount = 0
        self.wrongCount = 0
        self.selectedCorrectPairKeys = []
        self.productPerformance = questions.map {
            ProductPerformance(product: $0.product, wrongCount: 0, elapsedTime: 0)
        }
        self.currentQuestionStartTime = startTime
        self.startTime = startTime
    }

    var currentQuestion: ProductQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }

    var progressText: String {
        progressText(locale: .current)
    }

    func progressText(locale: Locale) -> String {
        L10n.progressText(
            current: min(currentQuestionIndex + 1, questions.count),
            total: questions.count,
            locale: locale
        )
    }

    var progressFraction: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(questions.count)
    }

    var isComplete: Bool {
        currentQuestionIndex >= questions.count
    }

    mutating func startCurrentQuestion(at date: Date = Date()) {
        currentQuestionStartTime = date
    }

    mutating func recordCorrectSelection(_ pair: MultiplicationPair, at date: Date = Date()) -> Bool {
        if selectedCorrectPairKeys.insert(pair.unorderedKey).inserted {
            correctCount += 1
        }

        guard
            let currentQuestion,
            currentQuestion.requiredPairKeys.isSubset(of: selectedCorrectPairKeys)
        else {
            return false
        }

        recordCurrentQuestionElapsedTime(endingAt: date)
        currentQuestionIndex += 1
        selectedCorrectPairKeys = []
        return true
    }

    mutating func recordWrongAnswer(at date: Date = Date()) {
        wrongCount += 1
        selectedCorrectPairKeys = []
        recordCurrentQuestionWrongAnswer()
    }

    mutating func finish(at date: Date = Date()) -> GameResult {
        endTime = date
        return GameResult(
            mode: mode,
            completedQuestions: questions.count,
            correctCount: correctCount,
            wrongCount: wrongCount,
            elapsedTime: date.timeIntervalSince(startTime),
            productPerformance: productPerformance
        )
    }

    private mutating func recordCurrentQuestionWrongAnswer() {
        guard
            let currentQuestion,
            let index = productPerformance.firstIndex(where: { $0.product == currentQuestion.product })
        else {
            return
        }

        productPerformance[index].wrongCount += 1
    }

    private mutating func recordCurrentQuestionElapsedTime(endingAt date: Date) {
        guard
            let currentQuestion,
            let index = productPerformance.firstIndex(where: { $0.product == currentQuestion.product })
        else {
            return
        }

        productPerformance[index].elapsedTime = date.timeIntervalSince(currentQuestionStartTime)
    }
}
