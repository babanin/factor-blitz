import SwiftUI

struct LeaderboardListView: View {
    let title: String
    let entries: [LeaderboardEntry]
    let highlightedEntryID: LeaderboardEntry.ID?
    @Environment(\.locale) private var locale

    init(
        title: String,
        entries: [LeaderboardEntry],
        highlightedEntryID: LeaderboardEntry.ID? = nil
    ) {
        self.title = title
        self.entries = entries
        self.highlightedEntryID = highlightedEntryID
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(title, systemImage: "trophy.fill")
                    .font(.headline.weight(.bold))
                Spacer()
            }

            if entries.isEmpty {
                Text(L10n.noScoresYet(locale: locale))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        LeaderboardRow(
                            rank: index + 1,
                            entry: entry,
                            isHighlighted: entry.id == highlightedEntryID
                        )
                    }
                }
            }
        }
    }
}

private struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry
    let isHighlighted: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: 10) {
            Text("\(rank)")
                .font(.headline.weight(.black))
                .foregroundStyle(isHighlighted ? .white : .secondary)
                .frame(width: 30, height: 30)
                .background(isHighlighted ? Color.accentColor : Color(.tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.playerName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(L10n.leaderboardDetail(
                    accuracy: TimeFormatter.percentage(entry.accuracy),
                    wrongCount: entry.wrongCount,
                    locale: locale
                ))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 8)

            Text(TimeFormatter.gameTime(entry.elapsedTime))
                .font(.system(.subheadline, design: .monospaced).weight(.black))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(12)
        .background(isHighlighted ? Color.accentColor.opacity(0.13) : Color(.secondarySystemGroupedBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isHighlighted ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
