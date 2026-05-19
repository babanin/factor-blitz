import XCTest
@testable import FactorBlitz

final class QuestionGeneratorTests: XCTestCase {
    private let generator = QuestionGenerator()

    func testFullTableUsesUniqueUnorderedPairs() {
        let questions = generator.questions(for: .fullTable)
        let keys = Set(questions.map(\.unorderedKey))

        XCTAssertEqual(questions.count, 55)
        XCTAssertEqual(keys.count, 55)
        XCTAssertTrue(keys.contains("1-1"))
        XCTAssertTrue(keys.contains("7-8"))
        XCTAssertTrue(keys.contains("10-10"))
    }

    func testDiagonalOnlyUsesSquares() {
        let questions = generator.questions(for: .diagonalOnly)

        XCTAssertEqual(questions.count, 10)
        XCTAssertTrue(questions.allSatisfy { $0.leftFactor == $0.rightFactor })
    }

    func testSingleNumberUsesSelectedNumber() {
        let questions = generator.questions(for: .singleNumber(7))

        XCTAssertEqual(questions.count, 10)
        XCTAssertTrue(questions.allSatisfy { $0.leftFactor == 7 || $0.rightFactor == 7 })
        XCTAssertEqual(Set(questions.map(\.unorderedKey)).count, 10)
    }

    func testAnswerOptionsContainOneCorrectUniquePair() {
        let correctPair = MultiplicationPair(leftFactor: 8, rightFactor: 8)
        let options = generator.answerOptions(for: correctPair)
        let correctOptions = options.filter(\.isCorrect)
        let keys = Set(options.map { $0.pair.unorderedKey })

        XCTAssertEqual(options.count, 4)
        XCTAssertEqual(correctOptions.count, 1)
        XCTAssertEqual(correctOptions.first?.pair, correctPair)
        XCTAssertEqual(keys.count, options.count)
    }

    func testWrongAnswerOptionsDoNotShareCorrectProduct() {
        let correctPair = MultiplicationPair(leftFactor: 3, rightFactor: 4)
        let options = generator.answerOptions(for: correctPair)
        let wrongOptions = options.filter { !$0.isCorrect }

        XCTAssertTrue(wrongOptions.allSatisfy { $0.pair.product != correctPair.product })
    }

    func testFullTableProductQuestionGroupsAllMatchingPairs() {
        let questions = generator.productQuestions(for: .fullTable)
        let product16 = questions.first { $0.product == 16 }

        XCTAssertEqual(Set(product16?.correctPairs.map(\.unorderedKey) ?? []), ["2-8", "4-4"])
    }

    func testLearningLevelProductQuestionUsesLevelScope() {
        let questions = generator.productQuestions(for: .learningLevel("level-eights"))
        let product16 = questions.first { $0.product == 16 }

        XCTAssertEqual(Set(product16?.correctPairs.map(\.unorderedKey) ?? []), ["2-8"])
    }

    func testProductQuestionsDoNotDuplicateReversedPairs() {
        let questions = generator.productQuestions(for: .learningLevel("level-eights"))
        let allKeys = questions.flatMap { $0.correctPairs.map(\.unorderedKey) }

        XCTAssertEqual(allKeys.count, Set(allKeys).count)
        XCTAssertTrue(allKeys.contains("2-8"))
        XCTAssertFalse(allKeys.contains("8-2"))
    }

    func testAnswerOptionsContainAllCorrectProductPairsAndNoDuplicates() {
        let question = ProductQuestion(
            product: 16,
            correctPairs: [
                MultiplicationPair(leftFactor: 2, rightFactor: 8),
                MultiplicationPair(leftFactor: 4, rightFactor: 4)
            ]
        )
        let options = generator.answerOptions(for: question)
        let correctKeys = Set(options.filter(\.isCorrect).map { $0.pair.unorderedKey })

        XCTAssertEqual(correctKeys, ["2-8", "4-4"])
        XCTAssertEqual(Set(options.map { $0.pair.unorderedKey }).count, options.count)
    }

    func testLearningLevelAnswerOptionsStayWithinLevelScope() {
        let question = ProductQuestion(
            product: 16,
            correctPairs: [MultiplicationPair(leftFactor: 2, rightFactor: 8)]
        )
        let options = generator.answerOptions(for: question, in: .learningLevel("level-eights"))
        let optionKeys = Set(options.map { $0.pair.unorderedKey })

        XCTAssertTrue(optionKeys.contains("2-8"))
        XCTAssertFalse(optionKeys.contains("4-4"))
        XCTAssertTrue(options.allSatisfy { $0.pair.leftFactor == 8 || $0.pair.rightFactor == 8 })
    }

    func testLearningPathSequenceAndScopes() {
        XCTAssertEqual(LearningLevel.all.map(\.id), [
            "level-ones",
            "level-twos",
            "level-fives",
            "level-tens",
            "level-threes",
            "level-fours",
            "level-easy-squares",
            "level-review-1",
            "level-sixes",
            "level-sevens",
            "level-eights",
            "level-nines",
            "level-hard-squares",
            "level-review-2",
            "level-full-table"
        ])

        let easySquareKeys = Set(LearningLevel.level(withID: "level-easy-squares")?.scope.pairs(in: 1...10).map(\.unorderedKey) ?? [])
        XCTAssertEqual(easySquareKeys, ["1-1", "2-2", "3-3", "4-4", "5-5"])
    }

    func testGameSessionStaysOnProductUntilAllCorrectPairsAreSelected() {
        let question = ProductQuestion(
            product: 16,
            correctPairs: [
                MultiplicationPair(leftFactor: 2, rightFactor: 8),
                MultiplicationPair(leftFactor: 4, rightFactor: 4)
            ]
        )
        var session = GameSession(mode: .fullTable, questions: [question])

        XCTAssertFalse(session.recordCorrectSelection(MultiplicationPair(leftFactor: 2, rightFactor: 8)))
        XCTAssertEqual(session.currentQuestionIndex, 0)
        XCTAssertEqual(session.correctCount, 1)

        XCTAssertTrue(session.recordCorrectSelection(MultiplicationPair(leftFactor: 4, rightFactor: 4)))
        XCTAssertTrue(session.isComplete)
        XCTAssertEqual(session.correctCount, 2)
    }

    func testWrongTapIncrementsWrongCountAndReducesAccuracy() {
        let question = ProductQuestion(
            product: 16,
            correctPairs: [MultiplicationPair(leftFactor: 2, rightFactor: 8)]
        )
        var session = GameSession(mode: .fullTable, questions: [question], startTime: Date())

        session.recordWrongAnswer()
        _ = session.recordCorrectSelection(MultiplicationPair(leftFactor: 2, rightFactor: 8))
        let result = session.finish(at: session.startTime.addingTimeInterval(10))

        XCTAssertEqual(result.wrongCount, 1)
        XCTAssertEqual(result.correctCount, 1)
        XCTAssertEqual(result.accuracy, 0.5)
    }

    func testWrongTapClearsPartialMultiAnswerProgress() {
        let question = ProductQuestion(
            product: 16,
            correctPairs: [
                MultiplicationPair(leftFactor: 2, rightFactor: 8),
                MultiplicationPair(leftFactor: 4, rightFactor: 4)
            ]
        )
        var session = GameSession(mode: .fullTable, questions: [question])

        _ = session.recordCorrectSelection(MultiplicationPair(leftFactor: 2, rightFactor: 8))
        session.recordWrongAnswer()

        XCTAssertTrue(session.selectedCorrectPairKeys.isEmpty)
        XCTAssertEqual(session.currentQuestionIndex, 0)
    }

    func testGameSessionTracksProductWrongCountsAndElapsedTime() {
        let start = Date(timeIntervalSince1970: 100)
        let question = ProductQuestion(
            product: 16,
            correctPairs: [MultiplicationPair(leftFactor: 2, rightFactor: 8)]
        )
        var session = GameSession(mode: .fullTable, questions: [question], startTime: start)

        session.startCurrentQuestion(at: start)
        session.recordWrongAnswer(at: start.addingTimeInterval(2))
        _ = session.recordCorrectSelection(
            MultiplicationPair(leftFactor: 2, rightFactor: 8),
            at: start.addingTimeInterval(7)
        )
        let result = session.finish(at: start.addingTimeInterval(8))

        XCTAssertEqual(result.productPerformance, [
            ProductPerformance(product: 16, wrongCount: 1, elapsedTime: 7)
        ])
    }

    func testProductPerformanceSortsByMostErrorsThenLongestTime() {
        let result = GameResult(
            mode: .fullTable,
            completedQuestions: 3,
            correctCount: 3,
            wrongCount: 3,
            elapsedTime: 20,
            productPerformance: [
                ProductPerformance(product: 9, wrongCount: 1, elapsedTime: 10),
                ProductPerformance(product: 16, wrongCount: 2, elapsedTime: 4),
                ProductPerformance(product: 25, wrongCount: 1, elapsedTime: 12)
            ]
        )

        XCTAssertEqual(result.sortedProductPerformance.map(\.product), [16, 25, 9])
    }

    func testProductPerformanceSeparatesErrorsFromCleanAnswers() {
        let result = GameResult(
            mode: .fullTable,
            completedQuestions: 4,
            correctCount: 4,
            wrongCount: 3,
            elapsedTime: 20,
            productPerformance: [
                ProductPerformance(product: 9, wrongCount: 0, elapsedTime: 10),
                ProductPerformance(product: 16, wrongCount: 2, elapsedTime: 4),
                ProductPerformance(product: 25, wrongCount: 1, elapsedTime: 12),
                ProductPerformance(product: 36, wrongCount: 0, elapsedTime: 15)
            ]
        )

        XCTAssertEqual(result.productPerformanceWithErrors.map(\.product), [16, 25])
        XCTAssertEqual(result.productPerformanceWithoutErrors.map(\.product), [36, 9])
    }

    func testAllCorrectProductPerformanceSortsByLongestTime() {
        let result = GameResult(
            mode: .fullTable,
            completedQuestions: 3,
            correctCount: 3,
            wrongCount: 0,
            elapsedTime: 20,
            productPerformance: [
                ProductPerformance(product: 9, wrongCount: 0, elapsedTime: 10),
                ProductPerformance(product: 16, wrongCount: 0, elapsedTime: 4),
                ProductPerformance(product: 25, wrongCount: 0, elapsedTime: 12)
            ]
        )

        XCTAssertEqual(result.sortedProductPerformance.map(\.product), [25, 9, 16])
    }

    func testGameTimeLabelsSecondsAndMinutes() {
        XCTAssertEqual(TimeFormatter.gameTime(12.34), "12.3s")
        XCTAssertEqual(TimeFormatter.gameTime(65.7), "1m 05.7s")
    }
}
