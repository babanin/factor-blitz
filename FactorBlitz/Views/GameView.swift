import SwiftUI

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
    @Environment(\.locale) private var locale
    let quit: () -> Void
    let completed: (GameResult) -> Void

    init(
        mode: GameMode,
        quit: @escaping () -> Void,
        completed: @escaping (GameResult) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: GameViewModel(mode: mode))
        self.quit = quit
        self.completed = completed
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 22) {
                topBar

                Spacer(minLength: 8)

                productCard

                answerGrid

                Spacer(minLength: 8)
            }
            .padding(20)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .onChange(of: viewModel.result) { _, result in
            guard let result else { return }
            completed(result)
        }
    }

    private var topBar: some View {
        VStack(spacing: 14) {
            HStack {
                Button {
                    viewModel.quit()
                    quit()
                } label: {
                    Label(L10n.quit(locale: locale), systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(.headline.weight(.bold))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(QuietIconButtonStyle())
                .accessibilityLabel(L10n.quitRoundAccessibility(locale: locale))

                Spacer()

                Text(viewModel.session.mode.localizedTitle(locale: locale))
                    .font(.headline.weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer()

                Text(viewModel.timerText)
                    .font(.system(.headline, design: .monospaced).weight(.bold))
                    .frame(minWidth: 64, alignment: .trailing)
            }

            ProgressView(value: viewModel.completedProgressFraction)
                .tint(.accentColor)

            HStack {
                Label(viewModel.progressText(locale: locale), systemImage: "flag.checkered")
                Spacer()
                Label("\(viewModel.session.wrongCount)", systemImage: "xmark.circle")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
        }
    }

    private var productCard: some View {
        VStack(spacing: 10) {
            Text(L10n.productTitle(locale: locale))
                .font(.headline)
                .foregroundStyle(.secondary)
            Text(viewModel.productText)
                .font(.system(size: 104, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
            Text(viewModel.hintText)
                .font(.title3.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private var answerGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(viewModel.answerOptions) { option in
                Button {
                    viewModel.select(option)
                } label: {
                    Text(option.pair.displayText)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .frame(maxWidth: .infinity)
                        .frame(height: 86)
                }
                .buttonStyle(AnswerButtonStyle(state: state(for: option)))
                .modifier(ShakeEffect(animatableData: shakeAmount(for: option)))
                .scaleEffect(scale(for: option))
                .animation(.spring(response: 0.24, dampingFraction: 0.65), value: viewModel.selectedAnswerID)
                .disabled(viewModel.isAnswerFeedbackActive || viewModel.isSelectedCorrect(option))
            }
        }
    }

    private func state(for option: AnswerOption) -> AnswerButtonStyle.State {
        if viewModel.isSelectedCorrect(option) {
            return .correct
        }

        guard viewModel.selectedAnswerID == option.id else { return .normal }
        return option.isCorrect ? .correct : .wrong
    }

    private func scale(for option: AnswerOption) -> CGFloat {
        guard viewModel.selectedAnswerID == option.id else { return 1 }
        return option.isCorrect ? 1.04 : 0.98
    }

    private func shakeAmount(for option: AnswerOption) -> CGFloat {
        guard viewModel.selectedAnswerID == option.id, option.isCorrect == false else { return 0 }
        return 1
    }
}

private struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: sin(animatableData * .pi * 6) * 8, y: 0))
    }
}
