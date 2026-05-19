import Foundation

enum TimeFormatter {
    static func gameTime(_ interval: TimeInterval) -> String {
        let totalTenths = Int((interval * 10).rounded(.down))
        let minutes = totalTenths / 600
        let seconds = (totalTenths / 10) % 60
        let tenths = totalTenths % 10

        if minutes > 0 {
            return String(format: "%dm %02d.%ds", minutes, seconds, tenths)
        } else {
            return String(format: "%d.%ds", seconds, tenths)
        }
    }

    static func percentage(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
