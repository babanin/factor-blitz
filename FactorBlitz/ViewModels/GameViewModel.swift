import Foundation

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var session: GameSession
    @Published private(set) var answerOptions: [AnswerOption] = []
    @Published private(set) var elapsedTime: TimeInterval = 0
    @Published private(set) var selectedAnswerID: AnswerOption.ID?
    @Published private(set) var lastAnswerWasCorrect: Bool?
    @Published private(set) var result: GameResult?

    private let questionGenerator: QuestionGenerator
    private let hapticPlayer: HapticPlaying
    private var timerTask: Task<Void, Never>?
    private var isResolvingAnswer = false

    init(
        mode: GameMode,
        questionGenerator: QuestionGenerator = QuestionGenerator(),
        hapticPlayer: HapticPlaying = HapticPlayer()
    ) {
        self.questionGenerator = questionGenerator
        self.hapticPlayer = hapticPlayer
        self.session = GameSession(mode: mode, questions: questionGenerator.productQuestions(for: mode))
        loadCurrentQuestion(resetTimer: true)
        startTimer()
    }

    deinit {
        timerTask?.cancel()
    }

    var currentQuestion: ProductQuestion? {
        session.currentQuestion
    }

    var productText: String {
        guard let currentQuestion else { return "" }
        return "\(currentQuestion.product)"
    }

    var hintText: String {
        currentQuestion?.pairCountText ?? ""
    }

    var progressText: String {
        session.progressText
    }

    func progressText(locale: Locale) -> String {
        session.progressText(locale: locale)
    }

    var completedProgressFraction: Double {
        guard !session.questions.isEmpty else { return 0 }
        return Double(session.currentQuestionIndex) / Double(session.questions.count)
    }

    var timerText: String {
        TimeFormatter.gameTime(elapsedTime)
    }

    func select(_ answer: AnswerOption) {
        guard
            !isResolvingAnswer,
            result == nil,
            !session.selectedCorrectPairKeys.contains(answer.pair.unorderedKey)
        else {
            return
        }

        isResolvingAnswer = true
        selectedAnswerID = answer.id
        lastAnswerWasCorrect = answer.isCorrect

        if answer.isCorrect {
            hapticPlayer.playCorrect()
            let didCompleteQuestion = session.recordCorrectSelection(answer.pair)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                self?.resolveCorrectAnswer(didCompleteQuestion: didCompleteQuestion)
            }
        } else {
            hapticPlayer.playWrong()
            session.recordWrongAnswer()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
                self?.clearWrongSelection()
            }
        }
    }

    func quit() {
        timerTask?.cancel()
    }

    func isSelectedCorrect(_ option: AnswerOption) -> Bool {
        session.selectedCorrectPairKeys.contains(option.pair.unorderedKey)
    }

    var isAnswerFeedbackActive: Bool {
        selectedAnswerID != nil
    }

    private func startTimer() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))

                guard !Task.isCancelled, let self else { return }
                self.elapsedTime = Date().timeIntervalSince(self.session.startTime)
            }
        }
    }

    private func loadCurrentQuestion() {
        loadCurrentQuestion(resetTimer: true)
    }

    private func loadCurrentQuestion(resetTimer: Bool) {
        guard let currentQuestion = session.currentQuestion else {
            answerOptions = []
            return
        }

        if resetTimer {
            session.startCurrentQuestion()
        }

        answerOptions = questionGenerator.answerOptions(for: currentQuestion, in: session.mode)
    }

    private func resolveCorrectAnswer(didCompleteQuestion: Bool) {
        selectedAnswerID = nil
        lastAnswerWasCorrect = nil
        isResolvingAnswer = false

        if didCompleteQuestion, session.isComplete {
            finishRound()
        } else if didCompleteQuestion {
            loadCurrentQuestion()
        }
    }

    private func clearWrongSelection() {
        selectedAnswerID = nil
        lastAnswerWasCorrect = nil
        isResolvingAnswer = false
        loadCurrentQuestion(resetTimer: false)
    }

    private func finishRound() {
        timerTask?.cancel()
        elapsedTime = Date().timeIntervalSince(session.startTime)
        result = session.finish()
    }
}
