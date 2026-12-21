import Foundation
import SwiftUI

// MARK: - FitnessKind Design-Tokens (1:1 Dark-Mode Standard wie Android, WebApp & Windows)
enum FKTheme {
    static let bg = Color(red: 0.04, green: 0.04, blue: 0.05)         // #0A0A0D
    static let surface = Color(red: 0.08, green: 0.08, blue: 0.11)    // #14141C
    static let card = Color(red: 0.11, green: 0.11, blue: 0.15)       // #1C1C26
    static let border = Color.white.opacity(0.14)
    static let red = Color(red: 1.0, green: 0.0, blue: 0.0)           // #FF0000
    static let crimson = Color(red: 0.78, green: 0.06, blue: 0.18)    // #C8102E
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.69, green: 0.71, blue: 0.75) // #B0B5C0
    static let okGreen = Color(red: 0.13, green: 0.77, blue: 0.37)
    static let warnAmber = Color(red: 0.96, green: 0.62, blue: 0.04)
}

// MARK: - Sprachsystem (Planung 4: Deutsch Ausgangssprache + Englisch vollstaendig)
enum FKLanguage: String, CaseIterable, Identifiable {
    case de = "de"
    case en = "en"
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .de: return "Deutsch"
        case .en: return "English"
        }
    }
}

enum FKL10n {
    static func t(_ key: String, lang: FKLanguage) -> String {
        if lang == .en, let en = enMap[key] { return en }
        return deMap[key] ?? key
    }

    private static let deMap: [String: String] = [
        "tab_home": "Home",
        "tab_training": "Training",
        "tab_community": "Community",
        "tab_crownbot": "CrownBot",
        "login_title": "Anmelden",
        "login_email": "E-Mail-Adresse",
        "login_password": "Passwort",
        "login_submit": "Jetzt einloggen",
        "login_register": "Neu registrieren",
        "login_guest": "Als Gast fortfahren",
        "login_forgot": "Passwort vergessen?",
        "pw_rules_hint": "Mind. 6 Zeichen, Groß- & Kleinbuchstabe, Zahl oder Sonderzeichen",
        "community_feed": "Feed",
        "community_moments": "Moments",
        "community_mine": "Mein Bereich",
        "community_search": "Mitglieder & Community suchen...",
        "courses_challenges": "Kurse & Challenges",
        "messages": "Nachrichten",
        "customer_service": "Kundenservice",
        "your_friends": "Deine Freunde",
        "studios": "Studios",
        "payments": "Bezahlung & Mitgliedschaft",
        "legal_studio": "Mein Fitnessstudio & Rechtstexte",
        "settings": "Einstellungen",
        "language": "Sprache",
        "appearance": "Erscheinungsbild",
        "profile_bitme": "Profilbild & BitMe",
        "delete_account": "Konto löschen",
        "logout": "Abmelden"
    ]

    private static let enMap: [String: String] = [
        "tab_home": "Home",
        "tab_training": "Training",
        "tab_community": "Community",
        "tab_crownbot": "CrownBot",
        "login_title": "Sign In",
        "login_email": "Email Address",
        "login_password": "Password",
        "login_submit": "Sign In",
        "login_register": "Create Account",
        "login_guest": "Continue as Guest",
        "login_forgot": "Forgot Password?",
        "pw_rules_hint": "At least 6 chars, uppercase & lowercase letter, number or symbol",
        "community_feed": "Feed",
        "community_moments": "Moments",
        "community_mine": "My Space",
        "community_search": "Search members & Community...",
        "courses_challenges": "Courses & Challenges",
        "messages": "Messages",
        "customer_service": "Customer Service",
        "your_friends": "Your Friends",
        "studios": "Studios",
        "payments": "Payments & Membership",
        "legal_studio": "My Studio & Legal",
        "settings": "Settings",
        "language": "Language",
        "appearance": "Appearance",
        "profile_bitme": "Profile Photo & BitMe",
        "delete_account": "Delete Account",
        "logout": "Sign Out"
    ]
}

// MARK: - Rollen (strikt aus accountStatus, 1:1 Android-Regel)
enum FKAccountStatus: String, CaseIterable, Codable {
    case active = "active"
    case prospect = "prospect"
    case former = "former"
    case guest = "guest"
    case staff = "staff"

    var labelDe: String {
        switch self {
        case .active: return "Mitglied"
        case .prospect: return "Interessent"
        case .former: return "Interessent (ehemalig)"
        case .guest: return "Gast"
        case .staff: return "Mitarbeiter"
        }
    }

    /// Gewollter Rollenunterschied: Mitarbeiter sehen den Kundenservice-Bereich nicht.
    var canSeeCustomerService: Bool {
        self != .staff
    }

    var canUseCommunity: Bool {
        self != .guest
    }
}

// MARK: - Passwort-Regeln (identisch Android / WebApp / Studio Manager)
struct FKPasswordValidation {
    let minLength: Bool
    let hasUpper: Bool
    let hasLower: Bool
    let hasNumberOrSymbol: Bool
    let matchesConfirm: Bool

    var isValidForLogin: Bool { minLength }
    var isValidForReset: Bool { minLength && hasUpper && hasLower && hasNumberOrSymbol && matchesConfirm }

    static func evaluate(_ pw: String, confirm: String? = nil) -> FKPasswordValidation {
        let minLen = pw.count >= 6
        let upper = pw.range(of: "[A-ZÄÖÜ]", options: .regularExpression) != nil
        let lower = pw.range(of: "[a-zäöü]", options: .regularExpression) != nil
        let numOrSym = pw.range(of: "[0-9!@#$%^&*(),.?\":{}|<>_\\-+=/\\\\\\[\\]~`]", options: .regularExpression) != nil
        let matches = confirm == nil ? true : (pw == confirm && !pw.isEmpty)
        return FKPasswordValidation(
            minLength: minLen,
            hasUpper: upper,
            hasLower: lower,
            hasNumberOrSymbol: numOrSym,
            matchesConfirm: matches
        )
    }
}

// MARK: - Gemeinsame Cloud-Datenmodelle (fitnessapp-c2e81 Firestore-Struktur)
struct FKUserSession: Codable {
    var uid: String
    var displayName: String
    var email: String
    var accountStatus: FKAccountStatus
    var studioName: String
    var initials: String
    var bio: String
    var membershipPlan: String
    var membershipPriceEur: String
    var bitMeEnabled: Bool
}

struct FKStudioItem: Identifiable, Codable {
    let id: String
    let name: String
    let address: String
    let hours: String
    let googleMapsUrl: String
    let sourceLabel: String
}

struct FKCourseItem: Identifiable, Codable {
    let id: String
    let title: String
    let category: String // "Kurs" | "Challenge"
    let schedule: String
    let trainer: String
    let spotsText: String
}

struct FKPostItem: Identifiable, Codable {
    let id: String
    let authorName: String
    let caption: String
    let timeLabel: String
    let likesCount: Int
    let commentsCount: Int
    let isMoment: Bool
}

struct FKLegalTexts: Codable {
    let impressum: String
    let datenschutz: String
    let agb: String
    let source: String
    let updatedAtBerlin: String
}

// MARK: - Firestore REST Client (gleiche Cloud-Datenwelt fitnessapp-c2e81, 0 Secrets im Repo)
final class FKCloudService {
    static let shared = FKCloudService()
    private let projectId = "fitnessapp-c2e81"
    private let baseUrl = "https://firestore.googleapis.com/v1/projects/fitnessapp-c2e81/databases/(default)/documents"

    static func berlinTimestampNow() -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.timeZone = TimeZone(identifier: "Europe/Berlin")
        fmt.dateFormat = "dd.MM.yyyy, HH:mm 'Uhr MEZ'"
        return fmt.string(from: Date())
    }

    func fetchPublicStudios() async -> (items: [FKStudioItem], source: String, error: String?) {
        guard let url = URL(string: "\(baseUrl)/studios?pageSize=25") else {
            return ([], "Cloud (studios)", "Ungültige Cloud-URL")
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 8
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
                return ([], "Cloud (studios)", "Cloud antwortete mit HTTP \(code) — Offline- oder Anmeldezustand aktiv.")
            }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let docs = json["documents"] as? [[String: Any]] else {
                return ([], "Cloud (studios)", nil)
            }
            let studios: [FKStudioItem] = docs.compactMap { doc in
                guard let fields = doc["fields"] as? [String: Any] else { return nil }
                func str(_ k: String) -> String {
                    (fields[k] as? [String: Any])?["stringValue"] as? String ?? ""
                }
                let name = str("name").isEmpty ? str("studioName") : str("name")
                if name.isEmpty { return nil }
                let docPath = doc["name"] as? String ?? UUID().uuidString
                let id = docPath.components(separatedBy: "/").last ?? UUID().uuidString
                return FKStudioItem(
                    id: id,
                    name: name,
                    address: str("address").isEmpty ? str("adresse") : str("address"),
                    hours: str("hours").isEmpty ? "Mo–So laut Studio-Plan" : str("hours"),
                    googleMapsUrl: str("googleMapsUrl"),
                    sourceLabel: "Firestore (studios) · \(Self.berlinTimestampNow())"
                )
            }
            return (studios, "Firestore (studios)", nil)
        } catch {
            return ([], "Cloud (studios)", "Netzwerk/Cloud aktuell nicht erreichbar (\(error.localizedDescription)).")
        }
    }
}
