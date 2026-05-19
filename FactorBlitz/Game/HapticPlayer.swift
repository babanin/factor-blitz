import UIKit

@MainActor
protocol HapticPlaying {
    func playCorrect()
    func playWrong()
}

struct HapticPlayer: HapticPlaying {
    func playCorrect() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func playWrong() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
