import Foundation

struct MultiplicationPair: Hashable, Identifiable {
    let leftFactor: Int
    let rightFactor: Int

    var id: String {
        "\(leftFactor)-\(rightFactor)"
    }

    var product: Int {
        leftFactor * rightFactor
    }

    var displayText: String {
        "\(leftFactor) × \(rightFactor)"
    }

    var unorderedKey: String {
        let lower = min(leftFactor, rightFactor)
        let upper = max(leftFactor, rightFactor)
        return "\(lower)-\(upper)"
    }

    var normalized: MultiplicationPair {
        MultiplicationPair(
            leftFactor: min(leftFactor, rightFactor),
            rightFactor: max(leftFactor, rightFactor)
        )
    }
}

struct ProductQuestion: Hashable, Identifiable {
    let product: Int
    let correctPairs: [MultiplicationPair]

    var id: Int {
        product
    }

    var requiredPairKeys: Set<String> {
        Set(correctPairs.map(\.unorderedKey))
    }

    var pairCountText: String {
        let label = correctPairs.count == 1 ? "pair" : "pairs"
        return "Find \(correctPairs.count) \(label)"
    }
}
