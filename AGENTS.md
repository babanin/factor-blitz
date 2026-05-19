# Factor Blitz Agent Guide

## Project Overview

Factor Blitz is a SwiftUI iOS app for practicing multiplication factors. Players enter a name, choose a learning path or practice mode, answer product-based factor questions, and review results with timing, accuracy, stars, product-level feedback, and local leaderboards.

The app is intentionally local-first. Player profiles, leaderboards, language preference, and learning progress are stored in `UserDefaults`; there is no backend or network dependency.

## Repository Layout

- `FactorBlitz/FactorBlitzApp.swift`: SwiftUI app entry point.
- `FactorBlitz/Views`: Screen and component views for home, game, results, leaderboards, and button styles.
- `FactorBlitz/ViewModels`: UI-facing state management, timer handling, answer resolution, and result creation.
- `FactorBlitz/Models`: Game data types, modes, learning levels, localization helpers, player profile, and result models.
- `FactorBlitz/Game`: Reusable game services such as question generation, leaderboard/progress persistence, haptics, and time formatting.
- `FactorBlitz/Localizable.xcstrings`: String catalog for English, Russian, Uzbek Latin, and Ukrainian UI text.
- `FactorBlitzTests`: XCTest coverage for question generation, session behavior, leaderboards, learning progress, localization, and formatting.

## Build And Test

Use the shared Xcode project and the `FactorBlitz` scheme.

```sh
xcodebuild -project FactorBlitz.xcodeproj \
  -scheme FactorBlitz \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build/DerivedData \
  build
```

For tests, use an installed simulator destination. Change the device name if the local Xcode installation does not have this runtime.

```sh
xcodebuild test -project FactorBlitz.xcodeproj \
  -scheme FactorBlitz \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -derivedDataPath .build/DerivedData
```

The project currently targets iOS 17.0 and Swift 6.0.

## Architecture Notes

- `ContentView` owns app-level navigation between home, active game, and result screens.
- `GameViewModel` is `@MainActor` and owns a single game round. It should remain the boundary for UI state, timer updates, answer feedback, and final `GameResult` creation.
- `QuestionGenerator` is pure game logic. Keep it deterministic in shape and easy to unit test, even though generated question and answer order is shuffled.
- `GameSession` records core round state: current product question, correct selections, wrong answers, elapsed product timing, and completion.
- `LeaderboardStore`, `LearningProgressStore`, and `AppLanguageStore` persist lightweight local state through injected `UserDefaults`. Preserve that injection pattern for tests.
- Learning levels are defined in `GameMode.swift`. Keep level IDs stable because they are used as persistence keys.
- `GameMode.id` values are leaderboard/progress identifiers. Treat them as persisted data contracts.

## Coding Conventions

- Follow the existing SwiftUI style: small view structs, computed subviews, and focused helper views in the same file when they are private to a screen.
- Keep model and game logic independent from SwiftUI where possible.
- Mark UI-facing observable stores and view models `@MainActor`.
- Prefer value types for game state and Codable structs for persisted records.
- Keep card radii and visual treatment consistent with existing views unless the whole design language is being changed.
- Do not introduce new persistence locations or external dependencies unless the feature requires it.
- Do not change stored keys, mode IDs, or learning level IDs without a migration plan and tests.

## Localization

- User-facing strings should go through `L10n` and `Localizable.xcstrings`.
- Keep dynamic string helpers in `L10n.swift` covered by tests when adding placeholders or new locales.
- The language picker supports system, English, Russian, Uzbek Latin, and Ukrainian. Preserve fallback behavior to system locale for invalid stored values.

## Testing Guidance

Add or update tests when changing:

- question generation, answer option generation, or learning level scopes;
- `GameSession` scoring, accuracy, timing, or completion rules;
- leaderboard ranking or persistence behavior;
- learning progress unlock rules;
- localization keys, dynamic placeholders, or language persistence;
- stable identifiers used by persistence.

Prefer tests with injected `UserDefaults(suiteName:)` for persistence code, matching the existing test pattern.

## Agent Workflow Notes

- Check the current file contents before editing; this workspace may contain user changes.
- Keep edits scoped to the requested feature or fix.
- Use `rg` for searches and `xcodebuild` for verification when practical.
- If simulator services are unavailable in a sandboxed environment, report the attempted command and the simulator-related failure rather than changing project code to work around it.
- Avoid committing generated Xcode user state or DerivedData output.
