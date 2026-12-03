import Foundation

/// The language a usage alias is asked for when Download Again subscribes to
/// a set (#179). pared's catalog ships `language_en` for every alias, which on
/// a Mac set to another language asks for the English models. System Settings
/// subscribes each alias as `language_<code>` for the Siri language, which is
/// also Apple Intelligence's: the two share one Language setting. PruneIt does
/// the same, and falls back to English for a language the alias does not
/// define, which is what it sent before and keeps the models usable.
nonisolated enum AppleIntelligenceAliasLanguage {
    /// One folder per alias, one plist per value it accepts.
    static let usageAliasesDirectory = "/System/Library/UnifiedAssetFramework/UsageAliases"
    static let english = "language_en"

    /// Siri's language as System Settings stores it, such as `en-US`, `pt-BR`
    /// or `zh-TW`. Nil when it has never been set.
    static func siriLanguage() -> String? {
        CFPreferencesCopyAppValue("Session Language" as CFString, "com.apple.assistant.backedup" as CFString) as? String
    }

    /// The values to try for a Siri language, most specific first: `zh-TW`
    /// gives `language_zh_TW` then `language_zh`, and `pt-BR` gives
    /// `language_pt_BR` then `language_pt`.
    static func candidates(for siriLanguage: String) -> [String] {
        let locale = Locale(identifier: siriLanguage)
        guard let code = locale.language.languageCode?.identifier, !code.isEmpty else { return [] }
        var values: [String] = []
        if let region = locale.region?.identifier, !region.isEmpty {
            values.append("language_\(code)_\(region)")
        }
        values.append("language_\(code)")
        return values
    }

    /// On macOS 27.2+, aliases like `com.apple.Settings.AppleIntelligence` prefix
    /// language plists with `isIFPEnabled_false_` / `isIFPEnabled_true_` instead of
    /// shipping bare `language_<code>.plist` files.
    static let ifpPrefixes = ["isIFPEnabled_false_", "isIFPEnabled_true_"]

    /// Whether a defined plist name represents the requested bare language token
    /// (e.g. `language_en` or `isIFPEnabled_false_language_en`).
    static func resolvedKey(for languageToken: String, in defined: Set<String>) -> String? {
        if defined.contains(languageToken) { return languageToken }
        for prefix in ifpPrefixes {
            let prefixed = prefix + languageToken
            if defined.contains(prefixed) { return prefixed }
        }
        return nil
    }

    /// True when `definedKey` represents a language entry (bare or IFP-prefixed).
    static func isLanguageEntry(_ definedKey: String, excludingEnglish: Bool = false) -> Bool {
        let stripped: String
        if definedKey.hasPrefix("language_") {
            stripped = definedKey
        } else if let prefix = ifpPrefixes.first(where: { definedKey.hasPrefix($0 + "language_") }) {
            stripped = String(definedKey.dropFirst(prefix.count))
        } else {
            return false
        }
        // Ignore `_useDefault_false` secondary variants when checking language coverage.
        guard !stripped.hasSuffix("_useDefault_false") else { return false }
        return excludingEnglish ? stripped != english : true
    }

    /// The first candidate `alias` defines on this Mac, else English.
    static func value(
        for alias: String,
        siriLanguage: String?,
        definedValues: (String) -> Set<String> = { defined(for: $0) }
    ) -> String {
        let defined = definedValues(alias)
        if let siriLanguage {
            for candidate in candidates(for: siriLanguage) {
                if let resolved = resolvedKey(for: candidate, in: defined) {
                    return resolved
                }
            }
        }
        return resolvedKey(for: english, in: defined) ?? english
    }

    /// The values macOS ships for `alias`: the plist names in its folder.
    /// Empty when the folder is missing or unreadable, which falls back to English.
    static func defined(for alias: String, directory: String = usageAliasesDirectory) -> Set<String> {
        let folder = (directory as NSString).appendingPathComponent(alias)
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder) else { return [] }
        return Set(names.filter { $0.hasSuffix(".plist") }.map { String($0.dropLast(".plist".count)) })
    }
}
