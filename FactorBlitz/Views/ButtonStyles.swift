import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.78 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary)
            .background(Color(.secondarySystemGroupedBackground).opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct NumberButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isSelected ? .white : .primary)
            .background(backgroundColor(isPressed: configuration.isPressed))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        if isSelected {
            return Color.accentColor.opacity(isPressed ? 0.78 : 1)
        }

        return Color(.secondarySystemGroupedBackground).opacity(isPressed ? 0.7 : 1)
    }
}

struct QuietIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary)
            .background(Color(.secondarySystemGroupedBackground).opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}

struct AnswerButtonStyle: ButtonStyle {
    enum State {
        case normal
        case correct
        case wrong
    }

    let state: State

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foregroundColor)
            .background(backgroundColor(isPressed: configuration.isPressed))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(borderColor, lineWidth: 2)
            )
    }

    private var foregroundColor: Color {
        switch state {
        case .normal:
            return .primary
        case .correct, .wrong:
            return .white
        }
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        switch state {
        case .normal:
            return Color(.secondarySystemGroupedBackground).opacity(isPressed ? 0.7 : 1)
        case .correct:
            return Color.green
        case .wrong:
            return Color.red
        }
    }

    private var borderColor: Color {
        switch state {
        case .normal:
            return Color.primary.opacity(0.08)
        case .correct:
            return Color.green.opacity(0.8)
        case .wrong:
            return Color.red.opacity(0.8)
        }
    }
}
