import SwiftUI

struct ResultView: View {
    let result: GameResult
    @ObservedObject var leaderboardStore: LeaderboardStore
    @ObservedObject var learningProgressStore: LearningProgressStore
    @Environment(\.locale) private var locale
    let playAgain: () -> Void
    let returnHome: () -> Void
    @State private var savedEntry: LeaderboardEntry?
    @State private var didSaveResult = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 26) {
                    VStack(spacing: 10) {
                        Text(L10n.roundComplete(locale: locale))
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .multilineTextAlignment(.center)
                        Text(result.mode.localizedTitle(locale: locale))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 12) {
                        ResultMetric(title: L10n.timeMetricTitle(locale: locale), value: TimeFormatter.gameTime(result.elapsedTime), systemImage: "timer")
                        ResultMetric(title: L10n.wrongAnswersMetricTitle(locale: locale), value: "\(result.wrongCount)", systemImage: "xmark.circle")
                        ResultMetric(title: L10n.accuracyMetricTitle(locale: locale), value: TimeFormatter.percentage(result.accuracy), systemImage: "target")
                        if result.mode.isLearningLevel {
                            ResultMetric(title: L10n.starsMetricTitle(locale: locale), value: L10n.starsValue(stars: result.earnedStars, locale: locale), systemImage: "star.fill")
                        }
                    }

                    if !result.productPerformance.isEmpty {
                        ProductReviewListView(
                            statsWithErrors: result.productPerformanceWithErrors,
                            statsWithoutErrors: result.productPerformanceWithoutErrors,
                            hasMistakes: result.wrongCount > 0
                        )
                    }

                    LeaderboardListView(
                        title: L10n.leaderboardTitle(
                            modeTitle: result.mode.localizedTitle(locale: locale),
                            locale: locale
                        ),
                        entries: leaderboardStore.entries(for: result.mode),
                        highlightedEntryID: highlightedEntryID
                    )

                    VStack(spacing: 12) {
                        Button(action: playAgain) {
                            Label(L10n.playAgain(locale: locale), systemImage: "arrow.clockwise")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Button(action: returnHome) {
                            Label(L10n.home(locale: locale), systemImage: "house")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            saveResultOnce()
        }
    }

    private var highlightedEntryID: LeaderboardEntry.ID? {
        guard
            let savedEntry,
            leaderboardStore.entries(for: result.mode).contains(where: { $0.id == savedEntry.id })
        else {
            return nil
        }

        return savedEntry.id
    }

    private func saveResultOnce() {
        guard !didSaveResult else { return }
        didSaveResult = true
        savedEntry = leaderboardStore.saveResult(result)
        learningProgressStore.saveResult(
            result,
            playerName: leaderboardStore.profile.name
        )
    }
}

private struct ProductReviewListView: View {
    @Environment(\.locale) private var locale
    let statsWithErrors: [ProductPerformance]
    let statsWithoutErrors: [ProductPerformance]
    let hasMistakes: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label(L10n.productReviewTitle(hasMistakes: hasMistakes, locale: locale), systemImage: "list.number")
                    .font(.headline.weight(.bold))
                Text(L10n.productReviewSubtitle(hasMistakes: hasMistakes, locale: locale))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if !statsWithErrors.isEmpty {
                ProductReviewSection(
                    title: L10n.productReviewErrorsSectionTitle(locale: locale),
                    stats: statsWithErrors
                )
            }

            if !statsWithoutErrors.isEmpty {
                ProductReviewSection(
                    title: L10n.productReviewCleanSectionTitle(locale: locale),
                    stats: statsWithoutErrors
                )
            }
        }
        .padding(16)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct ProductReviewSection: View {
    let title: String
    let stats: [ProductPerformance]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                ForEach(stats) { stat in
                    ProductReviewRow(stat: stat)
                }
            }
        }
    }
}

private struct ProductReviewRow: View {
    @Environment(\.locale) private var locale
    let stat: ProductPerformance

    var body: some View {
        HStack(spacing: 12) {
            Text("\(stat.product)")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(stat.wrongCount > 0 ? Color.red : Color.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(L10n.productReviewDetail(
                wrongCount: stat.wrongCount,
                elapsedTime: stat.elapsedTime,
                locale: locale
            ))
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)

            Spacer(minLength: 8)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct ResultMetric: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .background(Color.accentColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(16)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
