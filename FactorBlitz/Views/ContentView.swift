import SwiftUI

struct ContentView: View {
    @StateObject private var leaderboardStore = LeaderboardStore()
    @StateObject private var learningProgressStore = LearningProgressStore()
    @StateObject private var languageStore = AppLanguageStore()
    @State private var activeMode: GameMode?
    @State private var result: GameResult?
    @State private var roundID = UUID()

    var body: some View {
        Group {
            if let result {
                ResultView(
                    result: result,
                    leaderboardStore: leaderboardStore,
                    learningProgressStore: learningProgressStore,
                    playAgain: {
                        activeMode = result.mode
                        self.result = nil
                        roundID = UUID()
                    },
                    returnHome: {
                        activeMode = nil
                        self.result = nil
                    }
                )
            } else if let activeMode {
                GameView(
                    mode: activeMode,
                    quit: {
                        self.activeMode = nil
                    },
                    completed: { result in
                        self.result = result
                    }
                )
                .id(roundID)
            } else {
                HomeView(
                    leaderboardStore: leaderboardStore,
                    learningProgressStore: learningProgressStore,
                    languageStore: languageStore
                ) { mode in
                    activeMode = mode
                    roundID = UUID()
                }
            }
        }
        .environment(\.locale, languageStore.selectedLocale)
    }
}
