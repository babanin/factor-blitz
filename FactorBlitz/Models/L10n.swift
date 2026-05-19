import Foundation

enum L10n {
    static func homeTagline(locale: Locale) -> String {
        localized("home.tagline", locale: locale)
    }

    static func playerTitle(locale: Locale) -> String {
        localized("home.player.title", locale: locale)
    }

    static func playerSubtitle(locale: Locale) -> String {
        localized("home.player.subtitle", locale: locale)
    }

    static func namePlaceholder(locale: Locale) -> String {
        localized("home.name.placeholder", locale: locale)
    }

    static func languageTitle(locale: Locale) -> String {
        localized("home.language.title", locale: locale)
    }

    static func learningPathTitle(locale: Locale) -> String {
        localized("home.learningPath.title", locale: locale)
    }

    static func learningPathSubtitle(locale: Locale) -> String {
        localized("home.learningPath.subtitle", locale: locale)
    }

    static func practiceTitle(locale: Locale) -> String {
        localized("home.practice.title", locale: locale)
    }

    static func practiceSubtitle(locale: Locale) -> String {
        localized("home.practice.subtitle", locale: locale)
    }

    static func singleNumberSectionTitle(locale: Locale) -> String {
        localized("home.singleNumber.title", locale: locale)
    }

    static func singleNumberSectionSubtitle(locale: Locale) -> String {
        localized("home.singleNumber.subtitle", locale: locale)
    }

    static func startTimesTable(_ number: Int, locale: Locale) -> String {
        formatted("home.startTimesTableFormat", locale: locale, number)
    }

    static func quit(locale: Locale) -> String {
        localized("game.quit", locale: locale)
    }

    static func quitRoundAccessibility(locale: Locale) -> String {
        localized("game.quitRound.accessibility", locale: locale)
    }

    static func productTitle(locale: Locale) -> String {
        localized("game.product.title", locale: locale)
    }

    static func progressText(current: Int, total: Int, locale: Locale) -> String {
        formatted("game.progressFormat", locale: locale, current, total)
    }

    static func roundComplete(locale: Locale) -> String {
        localized("result.roundComplete", locale: locale)
    }

    static func timeMetricTitle(locale: Locale) -> String {
        localized("result.metric.time", locale: locale)
    }

    static func wrongAnswersMetricTitle(locale: Locale) -> String {
        localized("result.metric.wrongAnswers", locale: locale)
    }

    static func accuracyMetricTitle(locale: Locale) -> String {
        localized("result.metric.accuracy", locale: locale)
    }

    static func starsMetricTitle(locale: Locale) -> String {
        localized("result.metric.stars", locale: locale)
    }

    static func playAgain(locale: Locale) -> String {
        localized("result.playAgain", locale: locale)
    }

    static func home(locale: Locale) -> String {
        localized("result.home", locale: locale)
    }

    static func noScoresYet(locale: Locale) -> String {
        localized("leaderboard.noScoresYet", locale: locale)
    }

    static func leaderboardTitle(modeTitle: String, locale: Locale) -> String {
        formatted("leaderboard.titleFormat", locale: locale, modeTitle)
    }

    static func leaderboardDetail(accuracy: String, wrongCount: Int, locale: Locale) -> String {
        formatted("leaderboard.detailFormat", locale: locale, accuracy, wrongCount)
    }

    static func starsAccessibility(stars: Int, locale: Locale) -> String {
        formatted("accessibility.starsFormat", locale: locale, stars)
    }

    static func starsValue(stars: Int, locale: Locale) -> String {
        formatted("result.starsValueFormat", locale: locale, stars)
    }

    static func productReviewTitle(hasMistakes: Bool, locale: Locale) -> String {
        switch languageCode(for: locale) {
        case "ru":
            return "Разбор чисел"
        case "uk":
            return "Розбір чисел"
        case "uz":
            return "Sonlar tahlili"
        default:
            return "Number Review"
        }
    }

    static func productReviewSubtitle(hasMistakes: Bool, locale: Locale) -> String {
        switch languageCode(for: locale) {
        case "ru":
            return hasMistakes ? "Ошибки отделены от правильных ответов." : "Ошибок нет. Сначала числа, на которые ушло больше времени."
        case "uk":
            return hasMistakes ? "Помилки відокремлені від правильних відповідей." : "Помилок немає. Спочатку числа, на які пішло більше часу."
        case "uz":
            return hasMistakes ? "Xatolar to'g'ri javoblardan ajratilgan." : "Xato yo'q. Avval ko'proq vaqt ketgan sonlar."
        default:
            return hasMistakes ? "Mistakes are separated from clean answers." : "No mistakes. Longest answers are shown first."
        }
    }

    static func productReviewErrorsSectionTitle(locale: Locale) -> String {
        switch languageCode(for: locale) {
        case "ru":
            return "С ошибками"
        case "uk":
            return "З помилками"
        case "uz":
            return "Xatolar bor"
        default:
            return "Numbers With Mistakes"
        }
    }

    static func productReviewCleanSectionTitle(locale: Locale) -> String {
        switch languageCode(for: locale) {
        case "ru":
            return "Без ошибок"
        case "uk":
            return "Без помилок"
        case "uz":
            return "Xatosiz"
        default:
            return "Numbers Without Mistakes"
        }
    }

    static func productReviewDetail(wrongCount: Int, elapsedTime: TimeInterval, locale: Locale) -> String {
        switch languageCode(for: locale) {
        case "ru":
            return "\(wrongCount) ошибок · \(TimeFormatter.gameTime(elapsedTime))"
        case "uk":
            return "\(wrongCount) помилок · \(TimeFormatter.gameTime(elapsedTime))"
        case "uz":
            return "\(wrongCount) xato · \(TimeFormatter.gameTime(elapsedTime))"
        default:
            return "\(wrongCount) wrong · \(TimeFormatter.gameTime(elapsedTime))"
        }
    }

    static func modeTitle(_ mode: GameMode, locale: Locale) -> String {
        switch mode {
        case .fullTable:
            return localized("mode.fullTable.title", locale: locale)
        case .diagonalOnly:
            return localized("mode.diagonalOnly.title", locale: locale)
        case .singleNumber(let number):
            return formatted("mode.singleNumber.titleFormat", locale: locale, number)
        case .learningLevel(let levelID):
            return LearningLevel.level(withID: levelID)?.localizedTitle(locale: locale) ?? levelID
        }
    }

    static func modeSubtitle(_ mode: GameMode, locale: Locale) -> String {
        switch mode {
        case .fullTable:
            return localized("mode.fullTable.subtitle", locale: locale)
        case .diagonalOnly:
            return localized("mode.diagonalOnly.subtitle", locale: locale)
        case .singleNumber(let number):
            return formatted("mode.singleNumber.subtitleFormat", locale: locale, number)
        case .learningLevel(let levelID):
            return LearningLevel.level(withID: levelID)?.localizedSubtitle(locale: locale) ?? levelID
        }
    }

    static func learningLevelTitle(_ id: String, locale: Locale) -> String {
        switch id {
        case "level-ones":
            return localized("learning.level.ones.title", locale: locale)
        case "level-twos":
            return localized("learning.level.twos.title", locale: locale)
        case "level-fives":
            return localized("learning.level.fives.title", locale: locale)
        case "level-tens":
            return localized("learning.level.tens.title", locale: locale)
        case "level-threes":
            return localized("learning.level.threes.title", locale: locale)
        case "level-fours":
            return localized("learning.level.fours.title", locale: locale)
        case "level-easy-squares":
            return localized("learning.level.easySquares.title", locale: locale)
        case "level-review-1":
            return localized("learning.level.review1.title", locale: locale)
        case "level-sixes":
            return localized("learning.level.sixes.title", locale: locale)
        case "level-sevens":
            return localized("learning.level.sevens.title", locale: locale)
        case "level-eights":
            return localized("learning.level.eights.title", locale: locale)
        case "level-nines":
            return localized("learning.level.nines.title", locale: locale)
        case "level-hard-squares":
            return localized("learning.level.hardSquares.title", locale: locale)
        case "level-review-2":
            return localized("learning.level.review2.title", locale: locale)
        case "level-full-table":
            return localized("learning.level.fullTable.title", locale: locale)
        default:
            return id
        }
    }

    static func learningLevelSubtitle(_ id: String, locale: Locale) -> String {
        switch id {
        case "level-ones":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 1)
        case "level-twos":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 2)
        case "level-fives":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 5)
        case "level-tens":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 10)
        case "level-threes":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 3)
        case "level-fours":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 4)
        case "level-easy-squares":
            return localized("learning.level.easySquares.subtitle", locale: locale)
        case "level-review-1":
            return localized("learning.level.review1.subtitle", locale: locale)
        case "level-sixes":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 6)
        case "level-sevens":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 7)
        case "level-eights":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 8)
        case "level-nines":
            return formatted("learning.level.singleNumber.subtitleFormat", locale: locale, 9)
        case "level-hard-squares":
            return localized("learning.level.hardSquares.subtitle", locale: locale)
        case "level-review-2":
            return localized("learning.level.review2.subtitle", locale: locale)
        case "level-full-table":
            return localized("learning.level.fullTable.subtitle", locale: locale)
        default:
            return id
        }
    }

    private static func localized(_ key: String, locale: Locale) -> String {
        let bundle = Bundle(for: BundleToken.self)
        let languageCode = languageCode(for: locale)

        if
            let path = bundle.path(forResource: languageCode, ofType: "lproj"),
            let localizedBundle = Bundle(path: path)
        {
            return localizedBundle.localizedString(forKey: key, value: nil, table: nil)
        }

        if
            languageCode != "en",
            let path = bundle.path(forResource: "en", ofType: "lproj"),
            let localizedBundle = Bundle(path: path)
        {
            return localizedBundle.localizedString(forKey: key, value: nil, table: nil)
        }

        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    private static func formatted(_ key: String, locale: Locale, _ arguments: CVarArg...) -> String {
        String(format: localized(key, locale: locale), locale: locale, arguments: arguments)
    }

    private static func languageCode(for locale: Locale) -> String {
        let identifier = locale.identifier

        if identifier.hasPrefix("uz") {
            return "uz"
        }

        if identifier.hasPrefix("ru") {
            return "ru"
        }

        if identifier.hasPrefix("uk") {
            return "uk"
        }

        return "en"
    }
}

private final class BundleToken {}
