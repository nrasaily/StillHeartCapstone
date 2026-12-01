import Foundation
import NaturalLanguage

@MainActor
struct GuidedLanguageDetector {

    func detect(
        text: String,
        fallback: String
    ) -> String {

        let recognizer = NLLanguageRecognizer()

        recognizer.processString(text)

        guard let language = recognizer.dominantLanguage else {
            return fallback
        }

        let code = language.rawValue

        if fallback.split(separator: "-").first
            .map(String.init) == code {
            return fallback
        }

        return code
    }
}
