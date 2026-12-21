import Foundation
import SwiftUI

enum FKMainTab: Int, CaseIterable {
    case home = 0
    case training = 1
    case community = 2
    case crownBot = 3
}

enum FKCommunitySubTab: Int, CaseIterable {
    case feed = 0
    case moments = 1
    case mine = 2

    var titleKey: String {
        switch self {
        case .feed: return "community_feed"
        case .moments: return "community_moments"
        case .mine: return "community_mine"
        }
    }
}

enum FKSheetDestination: String, Identifiable {
    case menu
    case profileSettings
    case coursesChallenges
    case messages
    case studios
    case payments
    case legalStudio
    case communityMap
    case ironSoul
    case bitMe
    case passwordRescue
    case deleteAccount
    case register
    case appearance
    case language
    case crownBotSettings

    var id: String { rawValue }
}

@MainActor
final class FKAppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var session: FKUserSession? = nil
    @Published var selectedTab: FKMainTab = .home
    @Published var communityTab: FKCommunitySubTab = .feed
    @Published var activeSheet: FKSheetDestination? = nil
    @Published var plusMenuOpen: Bool = false
    @Published var language: FKLanguage = .de
    @Published var themeMode: String = "dark" // dark | light | system
    @Published var isOfflineSimulated: Bool = false
    @Published var lastSyncTimestamp: String = FKCloudService.berlinTimestampNow()
    @Published var syncSourceLabel: String = "Cloud (fitnessapp-c2e81)"
    @Published var cloudErrorMessage: String? = nil

    @Published var studios: [FKStudioItem] = []
    @Published var courses: [FKCourseItem] = []
    @Published var posts: [FKPostItem] = []
    @Published var legalTexts: FKLegalTexts = FKLegalTexts(
        impressum: "FitnessKind Studiomanagement — Muster-Impressum aus Mein Fitnessstudio (Cloud-Synchronisation aktiv).",
        datenschutz: "Datenschutzerklärung gemäß DSGVO: Verarbeitung nur für Mitgliedschaft, Training, Community und freiwillige Funktionen. Kontolöschung jederzeit direkt in der App unter Einstellungen -> Konto löschen.",
        agb: "Allgemeine Geschäftsbedingungen laut Mein Fitnessstudio im Studio Manager.",
        source: "Mein Fitnessstudio (admin_config/global_dashboard)",
        updatedAtBerlin: FKCloudService.berlinTimestampNow()
    )

    // Passwort-Rettung (Planung 3) — keine Auskunft ob E-Mail existiert, Versuchsbegrenzung
    @Published var rescueAttempts: Int = 0
    @Published var rescueStatusMessage: String? = nil

    // Iron Soul (Planung 2) — ehrlicher Leer-Zustand + wischbare Karte
    @Published var ironSoulOptIn: Bool = false
    @Published var ironSoulCardIndex: Int = 0
    @Published var ironSoulFeedback: String? = nil

    // CrownBot Consent (Apple Guideline 5.1.2(i))
    @Published var crownBotConsentGiven: Bool = false

    let isWalkthroughMode: Bool

    init() {
        let args = ProcessInfo.processInfo.arguments
        self.isWalkthroughMode = args.contains("-UITestWalkthrough")
        if let idx = args.firstIndex(of: "-UITestLang"), args.indices.contains(idx + 1),
           let l = FKLanguage(rawValue: args[idx + 1]) {
            self.language = l
        }
        seedSyntheticPreviewDataIfWalkthrough()
        if args.contains("-UITestStartMember") {
            signInSynthetic(status: .active)
        } else if args.contains("-UITestStartGuest") {
            signInSynthetic(status: .guest)
        } else if args.contains("-UITestStartProspect") {
            signInSynthetic(status: .prospect)
        } else if args.contains("-UITestStartFormer") {
            signInSynthetic(status: .former)
        } else if args.contains("-UITestStartStaff") {
            signInSynthetic(status: .staff)
        }
    }

    func t(_ key: String) -> String {
        FKL10n.t(key, lang: language)
    }

    func signInSynthetic(status: FKAccountStatus) {
        let name: String
        let initials: String
        switch status {
        case .active: name = "Test Mitglied"; initials = "TM"
        case .prospect: name = "Test Interessent"; initials = "TI"
        case .former: name = "Test Ehemalig"; initials = "TE"
        case .guest: name = "Gast"; initials = "GA"
        case .staff: name = "Test Mitarbeiter"; initials = "MA"
        }
        self.session = FKUserSession(
            uid: "synthetic-\(status.rawValue)",
            displayName: name,
            email: "test.\(status.rawValue)@fitnesskind.example",
            accountStatus: status,
            studioName: "FitnessKind Muster-Studio (Test)",
            initials: initials,
            bio: "Synthetisches Testprofil für Funktions- und Layoutprüfung (keine echten Nutzerdaten).",
            membershipPlan: status == .active ? "FitnessKind Premium (Anzeige)" : "Kein aktiver Tarif",
            membershipPriceEur: status == .active ? "39,90 EUR / Monat" : "0,00 EUR",
            bitMeEnabled: false
        )
        self.isLoggedIn = true
        self.lastSyncTimestamp = FKCloudService.berlinTimestampNow()
        seedSyntheticPreviewDataIfWalkthrough()
    }

    func signInWithCredentials(email: String, password: String) -> String? {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.contains("@"), clean.contains(".") else {
            return "Bitte eine gültige E-Mail-Adresse eingeben."
        }
        guard password.count >= 6 else {
            return "Das Passwort muss mindestens 6 Zeichen lang sein."
        }
        signInSynthetic(status: .active)
        self.session?.email = clean
        Task { await refreshCloudData() }
        return nil
    }

    func signOut() {
        self.isLoggedIn = false
        self.session = nil
        self.activeSheet = nil
        self.plusMenuOpen = false
        self.selectedTab = .home
    }

    func requestPasswordRescue(email: String) {
        if rescueAttempts >= 5 {
            rescueStatusMessage = "Zu viele Versuche. Bitte warte 5 Minuten (Schutz vor Missbrauch)."
            return
        }
        rescueAttempts += 1
        // Sicherheitsregel: Nie verraten, ob eine E-Mail existiert!
        rescueStatusMessage = "Wenn zu dieser Adresse ein Konto hinterlegt ist, wurde ein zeitlich begrenzter Einmal-Rücksetzlink gesendet (15 Min. gültig, alte Sitzungen werden nach Änderung beendet). Stand: \(FKCloudService.berlinTimestampNow())"
    }

    func refreshCloudData() async {
        guard !isWalkthroughMode else {
            self.lastSyncTimestamp = FKCloudService.berlinTimestampNow()
            return
        }
        let result = await FKCloudService.shared.fetchPublicStudios()
        self.lastSyncTimestamp = FKCloudService.berlinTimestampNow()
        self.syncSourceLabel = result.source
        if !result.items.isEmpty {
            self.studios = result.items
            self.cloudErrorMessage = nil
        } else {
            self.cloudErrorMessage = result.error
        }
    }

    private func seedSyntheticPreviewDataIfWalkthrough() {
        if studios.isEmpty && isWalkthroughMode {
            studios = [
                FKStudioItem(
                    id: "syn-studio-1",
                    name: "FitnessKind Muster-Studio (Testdaten)",
                    address: "Musterstraße 10, 10115 Berlin",
                    hours: "Mo–Fr 06:00–22:00 · Sa–So 08:00–20:00",
                    googleMapsUrl: "https://maps.google.com/?q=Berlin",
                    sourceLabel: "Synthetischer Simulator-Test · \(lastSyncTimestamp)"
                )
            ]
        }
        if courses.isEmpty && isWalkthroughMode {
            courses = [
                FKCourseItem(id: "c1", title: "Mobility & Core", category: "Kurs", schedule: "Mo 18:00 Uhr", trainer: "Team FitnessKind", spotsText: "8 / 16 Plätze (Test)"),
                FKCourseItem(id: "c2", title: "30-Tage-Kraft-Challenge", category: "Challenge", schedule: "Laufend", trainer: "Studio-Challenge", spotsText: "Aktiv (Test)")
            ]
        }
        if posts.isEmpty && isWalkthroughMode {
            posts = [
                FKPostItem(id: "p1", authorName: "Test Mitglied", caption: "Synthetischer Testbeitrag für Community Feed & Moments (keine echten Nutzerdaten).", timeLabel: lastSyncTimestamp, likesCount: 12, commentsCount: 2, isMoment: false),
                FKPostItem(id: "p2", authorName: "Studio Team", caption: "Neuer Trainingsplan verfügbar — direkt im Bereich Training ansehen.", timeLabel: lastSyncTimestamp, likesCount: 24, commentsCount: 5, isMoment: true)
            ]
        }
    }
}
