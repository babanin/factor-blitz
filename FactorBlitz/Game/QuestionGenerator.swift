import Foundation

struct QuestionGenerator {
    let tableRange: ClosedRange<Int>
    let answerCount: Int

    init(tableRange: ClosedRange<Int> = 1...10, answerCount: Int = 4) {
        self.tableRange = tableRange
        self.answerCount = answerCount
    }

    func questions(for mode: GameMode) -> [MultiplicationPair] {
        pairs(for: mode).shuffled()
    }

    func productQuestions(for mode: GameMode) -> [ProductQuestion] {
        let groupedPairs = Dictionary(grouping: pairs(for: mode), by: \.product)

        return groupedPairs.map { product, pairs in
            ProductQuestion(
                product: product,
                correctPairs: pairs.sorted { lhs, rhs in
                    if lhs.leftFactor != rhs.leftFactor {
                        return lhs.leftFactor < rhs.leftFactor
                    }

                    return lhs.rightFactor < rhs.rightFactor
                }
            )
        }
        .shuffled()
    }

    func answerOptions(for correctPair: MultiplicationPair) -> [AnswerOption] {
        answerOptions(for: ProductQuestion(product: correctPair.product, correctPairs: [correctPair]))
    }

    func answerOptions(for question: ProductQuestion) -> [AnswerOption] {
        answerOptions(for: question, in: .fullTable)
    }

    func answerOptions(for question: ProductQuestion, in mode: GameMode) -> [AnswerOption] {
        var usedKeys = question.requiredPairKeys
        var options = question.correctPairs.map { AnswerOption(pair: $0, isCorrect: true) }

        let wrongPairs = pairs(for: mode)
            .filter { pair in
                pair.product != question.product && !usedKeys.contains(pair.unorderedKey)
            }
            .shuffled()

        for pair in wrongPairs {
            guard options.count < max(answerCount, question.correctPairs.count) else { break }
            usedKeys.insert(pair.unorderedKey)
            options.append(AnswerOption(pair: pair, isCorrect: false))
        }

        return options.shuffled()
    }

    private func pairs(for mode: GameMode) -> [MultiplicationPair] {
        switch mode {
        case .fullTable:
            return uniqueFullTablePairs()
        case .diagonalOnly:
            return tableRange.map { MultiplicationPair(leftFactor: $0, rightFactor: $0) }
        case .singleNumber(let number):
            return tableRange.map {
                MultiplicationPair(leftFactor: number, rightFactor: $0).normalized
            }
        case .learningLevel:
            return mode.learningLevel?.scope.pairs(in: tableRange) ?? []
        }
    }

    private func uniqueFullTablePairs() -> [MultiplicationPair] {
        var pairs: [MultiplicationPair] = []

        for left in tableRange {
            for right in left...tableRange.upperBound {
                pairs.append(MultiplicationPair(leftFactor: left, rightFactor: right))
            }
        }

        return pairs
    }
}
