import Foundation

enum GameMode: Hashable, Identifiable {
    case fullTable
    case diagonalOnly
    case singleNumber(Int)
    case learningLevel(String)

    var id: String {
        switch self {
        case .fullTable:
            return "fullTable"
        case .diagonalOnly:
            return "diagonalOnly"
        case .singleNumber(let number):
            return "singleNumber-\(number)"
        case .learningLevel(let levelID):
            return levelID
        }
    }

    var title: String {
        localizedTitle(locale: .current)
    }

    func localizedTitle(locale: Locale) -> String {
        L10n.modeTitle(self, locale: locale)
    }

    var subtitle: String {
        localizedSubtitle(locale: .current)
    }

    func localizedSubtitle(locale: Locale) -> String {
        L10n.modeSubtitle(self, locale: locale)
    }

    var learningLevel: LearningLevel? {
        guard case .learningLevel(let levelID) = self else { return nil }
        return LearningLevel.level(withID: levelID)
    }

    var isLearningLevel: Bool {
        learningLevel != nil
    }

}

struct LearningLevel: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let scope: PairScope

    var mode: GameMode {
        .learningLevel(id)
    }

    var sequenceIndex: Int {
        Self.all.firstIndex(where: { $0.id == id }) ?? 0
    }

    func localizedTitle(locale: Locale) -> String {
        L10n.learningLevelTitle(id, locale: locale)
    }

    func localizedSubtitle(locale: Locale) -> String {
        L10n.learningLevelSubtitle(id, locale: locale)
    }

    static let all: [LearningLevel] = [
        LearningLevel(id: "level-ones", title: "1s", subtitle: "Pairs that include 1", scope: .singleNumber(1)),
        LearningLevel(id: "level-twos", title: "2s", subtitle: "Pairs that include 2", scope: .singleNumber(2)),
        LearningLevel(id: "level-fives", title: "5s", subtitle: "Pairs that include 5", scope: .singleNumber(5)),
        LearningLevel(id: "level-tens", title: "10s", subtitle: "Pairs that include 10", scope: .singleNumber(10)),
        LearningLevel(id: "level-threes", title: "3s", subtitle: "Pairs that include 3", scope: .singleNumber(3)),
        LearningLevel(id: "level-fours", title: "4s", subtitle: "Pairs that include 4", scope: .singleNumber(4)),
        LearningLevel(id: "level-easy-squares", title: "Easy Squares", subtitle: "Squares from 1×1 through 5×5", scope: .squares(1...5)),
        LearningLevel(id: "level-review-1", title: "Review 1", subtitle: "Review 1s, 2s, 3s, 4s, 5s, 10s, and easy squares", scope: .combined([
            .singleNumber(1),
            .singleNumber(2),
            .singleNumber(5),
            .singleNumber(10),
            .singleNumber(3),
            .singleNumber(4),
            .squares(1...5)
        ])),
        LearningLevel(id: "level-sixes", title: "6s", subtitle: "Pairs that include 6", scope: .singleNumber(6)),
        LearningLevel(id: "level-sevens", title: "7s", subtitle: "Pairs that include 7", scope: .singleNumber(7)),
        LearningLevel(id: "level-eights", title: "8s", subtitle: "Pairs that include 8", scope: .singleNumber(8)),
        LearningLevel(id: "level-nines", title: "9s", subtitle: "Pairs that include 9", scope: .singleNumber(9)),
        LearningLevel(id: "level-hard-squares", title: "Hard Squares", subtitle: "Squares from 6×6 through 10×10", scope: .squares(6...10)),
        LearningLevel(id: "level-review-2", title: "Review 2", subtitle: "Review 6s, 7s, 8s, 9s, and hard squares", scope: .combined([
            .singleNumber(6),
            .singleNumber(7),
            .singleNumber(8),
            .singleNumber(9),
            .squares(6...10)
        ])),
        LearningLevel(id: "level-full-table", title: "Full Table", subtitle: "All unique pairs from 1×1 to 10×10", scope: .fullTable)
    ]

    static func level(withID id: String) -> LearningLevel? {
        all.first { $0.id == id }
    }
}

indirect enum PairScope: Hashable {
    case fullTable
    case singleNumber(Int)
    case squares(ClosedRange<Int>)
    case combined([PairScope])

    func pairs(in tableRange: ClosedRange<Int>) -> [MultiplicationPair] {
        switch self {
        case .fullTable:
            return Self.fullTablePairs(in: tableRange)
        case .singleNumber(let number):
            return tableRange.map {
                MultiplicationPair(leftFactor: number, rightFactor: $0).normalized
            }
        case .squares(let range):
            return range
                .filter { tableRange.contains($0) }
                .map { MultiplicationPair(leftFactor: $0, rightFactor: $0) }
        case .combined(let scopes):
            var seenKeys: Set<String> = []
            var pairs: [MultiplicationPair] = []

            for scope in scopes {
                for pair in scope.pairs(in: tableRange) where seenKeys.insert(pair.unorderedKey).inserted {
                    pairs.append(pair)
                }
            }

            return pairs
        }
    }

    private static func fullTablePairs(in tableRange: ClosedRange<Int>) -> [MultiplicationPair] {
        var pairs: [MultiplicationPair] = []

        for left in tableRange {
            for right in left...tableRange.upperBound {
                pairs.append(MultiplicationPair(leftFactor: left, rightFactor: right))
            }
        }

        return pairs
    }
}
