import Foundation

struct AppConfiguration {
    var supabaseURL: URL?
    var supabaseAnonKey: String

    static var current: AppConfiguration {
        let info = Bundle.main.infoDictionary ?? [:]
        let urlString = (info["SUPABASE_URL"] as? String) ?? ""
        let anonKey = (info["SUPABASE_ANON_KEY"] as? String) ?? ""
        return AppConfiguration(
            supabaseURL: URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
            supabaseAnonKey: anonKey.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }

    var isBackendConfigured: Bool {
        supabaseURL != nil && !supabaseAnonKey.isEmpty
    }
}
