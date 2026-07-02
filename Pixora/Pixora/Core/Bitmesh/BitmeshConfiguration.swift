import Foundation

struct BitmeshConfiguration {
    let consumerKey: String
    let consumerSecret: String
    let baseURL: URL

    static let shared = BitmeshConfiguration()

    init(bundle: Bundle = .main) {
        consumerKey = Self.resolveValue(
            envKey: "BITMESH_CONSUMER_KEY",
            plistKey: "BitmeshConsumerKey",
            bundle: bundle
        )
        consumerSecret = Self.resolveValue(
            envKey: "BITMESH_CONSUMER_SECRET",
            plistKey: "BitmeshConsumerSecret",
            bundle: bundle
        )

        let baseURLString = Self.resolveValue(
            envKey: "BITMESH_BASE_URL",
            plistKey: "BitmeshBaseURL",
            bundle: bundle
        )
        let resolvedBaseURL = baseURLString.isEmpty ? Constants.bitmeshDefaultBaseURL : baseURLString
        baseURL = URL(string: resolvedBaseURL) ?? URL(string: Constants.bitmeshDefaultBaseURL)!
    }

    var isConfigured: Bool {
        !consumerKey.isEmpty && !consumerSecret.isEmpty
    }

    var imageEndpoint: URL {
        baseURL.appendingPathComponent("image")
    }

    private static func resolveValue(envKey: String, plistKey: String, bundle: Bundle) -> String {
        if let envValue = ProcessInfo.processInfo.environment[envKey],
           !envValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return envValue.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        if let plistValue = bundle.object(forInfoDictionaryKey: plistKey) as? String,
           !plistValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           !plistValue.hasPrefix("$(") {
            return plistValue.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        return ""
    }
}
