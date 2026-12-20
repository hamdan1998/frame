import Foundation
import SwiftUI

/// Supported interface languages in Frame, including live right-to-left (RTL) layout for Arabic.
public enum AppLanguage: String, CaseIterable, Identifiable, Codable, Sendable {
    case system = "system"
    case english = "en"
    case arabic = "ar"
    case turkish = "tr"
    case german = "de"
    case chineseSimplified = "zh-Hans"
    case spanish = "es"
    case french = "fr"
    case japanese = "ja"

    /// All 8 concrete languages (excluding `.system`).
    public static let concreteLanguages: [AppLanguage] = [
        .english,
        .arabic,
        .turkish,
        .german,
        .chineseSimplified,
        .spanish,
        .french,
        .japanese
    ]

    public var id: String { rawValue }

    /// Resolves `.system` against `Locale.preferredLanguages`, falling back to `.english`.
    public var resolved: AppLanguage {
        guard self == .system else { return self }
        return Self.resolve(preferredLanguages: Locale.preferredLanguages)
    }

    /// Pure resolver for preferred BCP-47 language identifiers (e.g. `["ar-SA", "en-US"]`).
    public static func resolve(preferredLanguages: [String]) -> AppLanguage {
        for rawTag in preferredLanguages {
            let normalized = rawTag
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
                .replacingOccurrences(of: "_", with: "-")
            guard !normalized.isEmpty else { continue }

            if normalized == "ar" || normalized.hasPrefix("ar-") {
                return .arabic
            }
            if normalized == "tr" || normalized.hasPrefix("tr-") {
                return .turkish
            }
            if normalized == "de" || normalized.hasPrefix("de-") {
                return .german
            }
            if normalized == "zh" || normalized.hasPrefix("zh-") {
                return .chineseSimplified
            }
            if normalized == "es" || normalized.hasPrefix("es-") {
                return .spanish
            }
            if normalized == "fr" || normalized.hasPrefix("fr-") {
                return .french
            }
            if normalized == "ja" || normalized.hasPrefix("ja-") {
                return .japanese
            }
            if normalized == "en" || normalized.hasPrefix("en-") {
                return .english
            }
        }
        return .english
    }

    /// Whether the resolved language uses right-to-left script and layout.
    public var isRTL: Bool {
        resolved == .arabic
    }

    /// SwiftUI layout direction corresponding to the resolved language.
    public var layoutDirection: LayoutDirection {
        isRTL ? .rightToLeft : .leftToRight
    }

    /// BCP-47 locale identifier of the resolved language (e.g. `"en"`, `"ar"`, `"zh-Hans"`).
    public var localeIdentifier: String {
        resolved.rawValue
    }

    /// `Foundation.Locale` matching `localeIdentifier`.
    public var locale: Locale {
        Locale(identifier: localeIdentifier)
    }

    /// Native display name shown in language pickers.
    /// Concrete languages always display their own native autonym; `.system` returns `"System Default"`.
    public var nativeDisplayName: String {
        switch self {
        case .system: return "System Default"
        case .english: return "English"
        case .arabic: return "العربية"
        case .turkish: return "Türkçe"
        case .german: return "Deutsch"
        case .chineseSimplified: return "简体中文"
        case .spanish: return "Español"
        case .french: return "Français"
        case .japanese: return "日本語"
        }
    }

    /// Localized picker label: translates `.system` into `uiLanguage` while keeping each concrete
    /// language in its native autonym so users can always recognize their own language.
    public func displayName(in uiLanguage: AppLanguage) -> String {
        if self == .system {
            return L10n.t(.languageSystemDefault, language: uiLanguage)
        }
        return nativeDisplayName
    }
}
