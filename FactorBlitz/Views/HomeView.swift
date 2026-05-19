import SwiftUI

struct HomeView: View {
    @ObservedObject var leaderboardStore: LeaderboardStore
    @ObservedObject var learningProgressStore: LearningProgressStore
    @ObservedObject var languageStore: AppLanguageStore
    @Environment(\.locale) private var locale
    @State private var playerName: String
    @State private var selectedNumber = 7
    let startGame: (GameMode) -> Void

    init(
        leaderboardStore: LeaderboardStore,
        learningProgressStore: LearningProgressStore,
        languageStore: AppLanguageStore,
        startGame: @escaping (GameMode) -> Void
    ) {
        self.leaderboardStore = leaderboardStore
        self.learningProgressStore = learningProgressStore
        self.languageStore = languageStore
        self.startGame = startGame
        _playerName = State(initialValue: leaderboardStore.profile.name)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        profileSection
                        learningPathSection
                        practiceModesSection
                        singleNumberSection
                    }
                    .padding(24)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationBarHidden(true)
        }
        .onChange(of: playerName) { _, _ in
            saveProfile()
        }
    }

    private var isProfileComplete: Bool {
        PlayerProfile.normalized(name: playerName).isComplete
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Factor Blitz")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.75)

            Text(L10n.homeTagline(locale: locale))
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.playerTitle(locale: locale))
                    .font(.title2.weight(.bold))
                Text(L10n.playerSubtitle(locale: locale))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            TextField(L10n.namePlaceholder(locale: locale), text: $playerName)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            HStack(spacing: 12) {
                Text(L10n.languageTitle(locale: locale))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                Spacer()

                Picker(
                    L10n.languageTitle(locale: locale),
                    selection: $languageStore.selectedLanguage
                ) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(.horizontal, 2)
        }
        .padding(18)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var learningPathSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.learningPathTitle(locale: locale))
                    .font(.title2.weight(.bold))
                Text(L10n.learningPathSubtitle(locale: locale))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 10) {
                ForEach(LearningLevel.all) { level in
                    let isUnlocked = learningProgressStore.isUnlocked(level, playerName: playerName)
                    let progress = learningProgressStore.progress(for: level, playerName: playerName)

                    LearningLevelButton(
                        level: level,
                        progress: progress,
                        isUnlocked: isUnlocked && isProfileComplete
                    ) {
                        startLearningLevel(level, isUnlocked: isUnlocked)
                    }
                    .disabled(!isProfileComplete || !isUnlocked)
                    .opacity(isProfileComplete && isUnlocked ? 1 : 0.58)
                }
            }
        }
        .padding(18)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var practiceModesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.practiceTitle(locale: locale))
                    .font(.title2.weight(.bold))
                Text(L10n.practiceSubtitle(locale: locale))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 14) {
                ModeButton(mode: .fullTable) {
                    startIfProfileComplete(.fullTable)
                }
                .disabled(!isProfileComplete)
                .opacity(isProfileComplete ? 1 : 0.55)

                LeaderboardListView(
                    title: L10n.leaderboardTitle(
                        modeTitle: GameMode.fullTable.localizedTitle(locale: locale),
                        locale: locale
                    ),
                    entries: leaderboardStore.entries(for: .fullTable)
                )

                ModeButton(mode: .diagonalOnly) {
                    startIfProfileComplete(.diagonalOnly)
                }
                .disabled(!isProfileComplete)
                .opacity(isProfileComplete ? 1 : 0.55)

                LeaderboardListView(
                    title: L10n.leaderboardTitle(
                        modeTitle: GameMode.diagonalOnly.localizedTitle(locale: locale),
                        locale: locale
                    ),
                    entries: leaderboardStore.entries(for: .diagonalOnly)
                )
            }
        }
        .padding(18)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var singleNumberSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.singleNumberSectionTitle(locale: locale))
                    .font(.title2.weight(.bold))
                Text(L10n.singleNumberSectionSubtitle(locale: locale))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                ForEach(1...10, id: \.self) { number in
                    Button {
                        selectedNumber = number
                    } label: {
                        Text("\(number)")
                            .font(.title3.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                    }
                    .buttonStyle(NumberButtonStyle(isSelected: selectedNumber == number))
                }
            }

            Button {
                startIfProfileComplete(.singleNumber(selectedNumber))
            } label: {
                Label(L10n.startTimesTable(selectedNumber, locale: locale), systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!isProfileComplete)
            .opacity(isProfileComplete ? 1 : 0.55)
            .padding(.top, 2)

            LeaderboardListView(
                title: L10n.leaderboardTitle(
                    modeTitle: GameMode.singleNumber(selectedNumber).localizedTitle(locale: locale),
                    locale: locale
                ),
                entries: leaderboardStore.entries(for: .singleNumber(selectedNumber))
            )
        }
        .padding(18)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func saveProfile() {
        leaderboardStore.updateProfile(name: playerName)
    }

    private func startIfProfileComplete(_ mode: GameMode) {
        saveProfile()

        guard isProfileComplete else { return }
        startGame(mode)
    }

    private func startLearningLevel(_ level: LearningLevel, isUnlocked: Bool) {
        saveProfile()

        guard isProfileComplete, isUnlocked else { return }
        startGame(level.mode)
    }
}

private struct LearningLevelButton: View {
    let level: LearningLevel
    let progress: LearningLevelProgress
    let isUnlocked: Bool
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: isUnlocked ? "play.circle.fill" : "lock.fill")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(isUnlocked ? Color.accentColor : Color.secondary)
                    .frame(width: 44, height: 44)
                    .background((isUnlocked ? Color.accentColor : Color.secondary).opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(level.localizedTitle(locale: locale))
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(level.localizedSubtitle(locale: locale))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 5) {
                    StarRatingView(stars: progress.bestStars)
                    if progress.completions > 0 {
                        Text(TimeFormatter.percentage(progress.bestAccuracy))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(level.localizedTitle(locale: locale))
    }
}

private struct StarRatingView: View {
    let stars: Int
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...3, id: \.self) { index in
                Image(systemName: index <= stars ? "star.fill" : "star")
                    .font(.caption.weight(.black))
                    .foregroundStyle(index <= stars ? Color.yellow : Color.secondary.opacity(0.55))
            }
        }
        .accessibilityLabel(L10n.starsAccessibility(stars: stars, locale: locale))
    }
}

private struct ModeButton: View {
    let mode: GameMode
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: iconName)
                    .font(.title2.weight(.bold))
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.localizedTitle(locale: locale))
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(mode.localizedSubtitle(locale: locale))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(mode.localizedTitle(locale: locale))
    }

    private var iconName: String {
        switch mode {
        case .fullTable:
            return "square.grid.3x3.fill"
        case .diagonalOnly:
            return "slash.circle.fill"
        case .singleNumber:
            return "number.circle.fill"
        case .learningLevel:
            return "graduationcap.fill"
        }
    }
}
