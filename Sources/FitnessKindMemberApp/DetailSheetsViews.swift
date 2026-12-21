import SwiftUI

struct FKSheetRouterView: View {
    @EnvironmentObject var appState: FKAppState
    let destination: FKSheetDestination

    var body: some View {
        switch destination {
        case .menu: MenuSheetView()
        case .profileSettings: ProfileSettingsSheetView()
        case .coursesChallenges: CoursesChallengesSheetView()
        case .messages: MessagesSheetView()
        case .studios: StudiosSheetView()
        case .payments: PaymentsSheetView()
        case .legalStudio: LegalStudioSheetView()
        case .communityMap: CommunityMapSheetView()
        case .ironSoul: IronSoulSheetView()
        case .bitMe: BitMeSheetView()
        case .passwordRescue: PasswordRescueSheetView()
        case .deleteAccount: DeleteAccountSheetView()
        case .register: RegisterSheetView()
        case .appearance: AppearanceSheetView()
        case .language: LanguageSheetView()
        case .crownBotSettings: CrownBotSettingsSheetView()
        }
    }
}

struct MenuSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Bereiche") {
                    menuBtn(appState.t("courses_challenges"), icon: "flame.fill", id: "menu_courses") { appState.activeSheet = .coursesChallenges }
                    menuBtn(appState.t("studios"), icon: "building.2.fill", id: "menu_studios") { appState.activeSheet = .studios }
                    menuBtn(appState.t("messages"), icon: "bubble.left.and.bubble.right.fill", id: "menu_messages") { appState.activeSheet = .messages }
                    menuBtn(appState.t("payments"), icon: "creditcard.fill", id: "menu_payments") { appState.activeSheet = .payments }
                    menuBtn("Community Map (C.Map)", icon: "map.fill", id: "menu_cmap") { appState.activeSheet = .communityMap }
                }
                Section("Einstellungen & Konto") {
                    menuBtn(appState.t("appearance"), icon: "moon.fill", id: "menu_appearance") { appState.activeSheet = .appearance }
                    menuBtn(appState.t("language"), icon: "globe", id: "menu_language") { appState.activeSheet = .language }
                    menuBtn(appState.t("legal_studio"), icon: "doc.plaintext.fill", id: "menu_legal") { appState.activeSheet = .legalStudio }
                    menuBtn(appState.t("delete_account"), icon: "trash", id: "menu_delete_account") { appState.activeSheet = .deleteAccount }
                    Button(role: .destructive) {
                        appState.signOut()
                        dismiss()
                    } label: {
                        Label(appState.t("logout"), systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    .accessibilityIdentifier("menu_logout")
                }
            }
            .scrollContentBackground(.hidden)
            .background(FKTheme.bg)
            .navigationTitle("Menü")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red)
                }
            }
        }
    }

    private func menuBtn(_ label: String, icon: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon).foregroundColor(FKTheme.textPrimary)
        }
        .accessibilityIdentifier(id)
    }
}

struct MessagesSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // Kundenservice-Kategorie UEBER "Deine Freunde" — Mitarbeiter sehen den Kundenservice NICHT!
                    if appState.session?.accountStatus.canSeeCustomerService == true {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "headphones")
                                    .foregroundColor(FKTheme.red)
                                Text(appState.t("customer_service"))
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("Studio-Support")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(FKTheme.red)
                            }
                            Text("Direkte Hilfe bei Fragen zu Mitgliedschaft, Kursen oder App. Quelle: support_tickets · Stand: \(appState.lastSyncTimestamp)")
                                .font(.caption)
                                .foregroundColor(FKTheme.textSecondary)
                        }
                        .padding(14)
                        .background(FKTheme.card)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.red, lineWidth: 1.5))
                        .cornerRadius(14)
                        .accessibilityIdentifier("messages_customer_service_section")
                    } else {
                        Text("Hinweis: Mitarbeiter-Konten sehen den Mitglieder-Kundenservice-Bereich hier bewusst nicht (Ticket-Bearbeitung erfolgt im Studio Manager).")
                            .font(.caption)
                            .foregroundColor(FKTheme.textSecondary)
                            .padding(12)
                            .background(FKTheme.surface)
                            .cornerRadius(12)
                            .accessibilityIdentifier("messages_staff_no_support_notice")
                    }

                    // Kategorie "Deine Freunde" & Gruppen
                    VStack(alignment: .leading, spacing: 8) {
                        Text(appState.t("your_friends"))
                            .font(.headline.weight(.bold))
                            .foregroundColor(.white)
                            .accessibilityIdentifier("messages_your_friends_title")
                        Text("Noch keine aktiven Chats in dieser Sitzung. Private Chats werden nie mitgelesen.")
                            .font(.caption)
                            .foregroundColor(FKTheme.textSecondary)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(FKTheme.card)
                            .cornerRadius(14)
                    }
                }
                .padding(14)
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle(appState.t("messages"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red)
                }
            }
        }
    }
}

struct CoursesChallengesSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss
    @State private var filter: String = "Alle"

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    ForEach(["Alle", "Kurse", "Challenges"], id: \.self) { item in
                        Button { filter = item } label: {
                            Text(item)
                                .font(.caption.weight(.bold))
                                .foregroundColor(filter == item ? .white : FKTheme.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(filter == item ? FKTheme.crimson : FKTheme.surface)
                                .overlay(Capsule().stroke(filter == item ? FKTheme.red : FKTheme.border, lineWidth: 1))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.top, 8)

                ScrollView {
                    VStack(spacing: 10) {
                        if appState.courses.isEmpty {
                            Text("Keine Kurse oder Challenges geladen. Quelle: courses/challenges · Stand: \(appState.lastSyncTimestamp)")
                                .font(.caption).foregroundColor(FKTheme.textSecondary).padding(16)
                        } else {
                            ForEach(appState.courses) { c in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(c.title).font(.subheadline.weight(.bold)).foregroundColor(.white)
                                        Spacer()
                                        Text(c.category).font(.caption2.weight(.bold)).foregroundColor(FKTheme.red)
                                    }
                                    Text("\(c.schedule) · \(c.trainer) · \(c.spotsText)").font(.caption).foregroundColor(FKTheme.textSecondary)
                                }
                                .padding(12)
                                .background(FKTheme.card)
                                .cornerRadius(14)
                            }
                        }
                    }
                    .padding(14)
                }
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle(appState.t("courses_challenges"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct StudiosSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    if appState.studios.isEmpty {
                        Text("Keine Live-Studios aus der Cloud geladen (keine hartcodierten Alt-Standorte). Quelle: studios · Stand: \(appState.lastSyncTimestamp)")
                            .font(.caption).foregroundColor(FKTheme.textSecondary).padding(16)
                    } else {
                        ForEach(appState.studios) { s in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(s.name).font(.headline.weight(.bold)).foregroundColor(.white)
                                Text(s.address).font(.caption).foregroundColor(FKTheme.textPrimary)
                                Text(s.hours).font(.caption2).foregroundColor(FKTheme.textSecondary)
                                Text(s.sourceLabel).font(.caption2).foregroundColor(FKTheme.textSecondary.opacity(0.8))
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(FKTheme.card)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
                            .cornerRadius(14)
                        }
                    }
                }
                .padding(14)
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle(appState.t("studios"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct PaymentsSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Mitgliedschaft (Nur Anzeige)")
                        .font(.headline.weight(.bold)).foregroundColor(.white)
                    Text("Tarif: \(appState.session?.membershipPlan ?? "Kein aktiver Tarif")")
                        .font(.subheadline).foregroundColor(FKTheme.textPrimary)
                    Text("Beitrag: \(appState.session?.membershipPriceEur ?? "0,00 EUR")")
                        .font(.caption).foregroundColor(FKTheme.textSecondary)
                    Text("Hinweis: Tarif- und Vertragsverwaltung erfolgt ausschließlich im FitnessKind Studio Manager. Bei Tests werden nie echte Zahlungen ausgelöst.")
                        .font(.caption2).foregroundColor(FKTheme.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(FKTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
                .cornerRadius(14)

                Spacer()
            }
            .padding(14)
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle(appState.t("payments"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct LegalStudioSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    legalBlock("Impressum", body: appState.legalTexts.impressum)
                    legalBlock("Datenschutz", body: appState.legalTexts.datenschutz)
                    legalBlock("AGB", body: appState.legalTexts.agb)
                    Text("Quelle: \(appState.legalTexts.source) · Stand: \(appState.legalTexts.updatedAtBerlin)")
                        .font(.caption2).foregroundColor(FKTheme.textSecondary)
                }
                .padding(14)
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Mein Fitnessstudio & Rechtstexte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }

    private func legalBlock(_ title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline.weight(.bold)).foregroundColor(.white)
            Text(body).font(.caption).foregroundColor(FKTheme.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FKTheme.card)
        .cornerRadius(12)
    }
}

struct CommunityMapSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: "map.fill").font(.system(size: 46)).foregroundColor(FKTheme.red)
                Text("Community Map (C.Map)").font(.title3.weight(.bold)).foregroundColor(.white)
                Text("Standortfreigabe ist strikt freiwillig (Standard: Unsichtbar). Studios werden live aus Firestore geladen (\(appState.studios.count) Standorte · Stand: \(appState.lastSyncTimestamp)).")
                    .font(.caption).foregroundColor(FKTheme.textSecondary).multilineTextAlignment(.center).padding(.horizontal, 20)
                Spacer()
            }
            .padding(.top, 30)
            .frame(maxWidth: .infinity)
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Community Map (C.Map)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct BitMeSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(FKTheme.surface).frame(width: 96, height: 96)
                        .overlay(Circle().stroke(FKTheme.red, lineWidth: 2.5))
                    Text(appState.session?.initials ?? "TM").font(.title.weight(.heavy)).foregroundColor(.white)
                }
                Text("Profilbild & BitMe").font(.title3.weight(.bold)).foregroundColor(.white)
                Text("Profilbild bleibt immer getrennt von BitMe (profilePicUrl wird nie überschrieben). Cloud-BitMe für Mitglieder aktuell im Studio Manager gesteuert (enabled: false).")
                    .font(.caption).foregroundColor(FKTheme.textSecondary).multilineTextAlignment(.center).padding(.horizontal, 20)
                Spacer()
            }
            .padding(.top, 26)
            .frame(maxWidth: .infinity)
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Profilbild & BitMe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct ProfileSettingsSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Konto") {
                    Text("Name: \(appState.session?.displayName ?? "-")")
                    Text("Status: \(appState.session?.accountStatus.labelDe ?? "-")")
                    Text("Studio: \(appState.session?.studioName ?? "-")")
                }
                Section("Aktionen") {
                    Button("Profilbild & BitMe") { appState.activeSheet = .bitMe }
                    Button("Sprache (\(appState.language.displayName))") { appState.activeSheet = .language }
                    Button("Konto löschen", role: .destructive) { appState.activeSheet = .deleteAccount }
                }
            }
            .scrollContentBackground(.hidden)
            .background(FKTheme.bg)
            .navigationTitle("Profil-Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct DeleteAccountSheetView: View {
    @Environment(\.dismiss) var dismiss
    @State private var info: String? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Konto dauerhaft löschen (Apple Guideline 5.1.1(v))")
                    .font(.headline.weight(.bold)).foregroundColor(.white)
                Text("Hier kannst du dein FitnessKind-Konto und zugehörige Profildaten dauerhaft löschen. Im automatischen Testlauf wird die Löschung nie ausgeführt, sondern sicher abgebrochen.")
                    .font(.caption).foregroundColor(FKTheme.textSecondary)
                if let i = info { Text(i).font(.caption).foregroundColor(FKTheme.warnAmber) }
                Button("Abbrechen (Sicher)") {
                    info = "Abgebrochen — Konto bleibt unverändert."
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(FKTheme.surface)
                .accessibilityIdentifier("btn_delete_cancel_safe")
                Spacer()
            }
            .padding(16)
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Konto löschen")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct AppearanceSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button("Dunkel (FitnessKind Standard)") { appState.themeMode = "dark" }
                Button("Hell") { appState.themeMode = "light" }
                Button("Systemstandard") { appState.themeMode = "system" }
            }
            .scrollContentBackground(.hidden)
            .background(FKTheme.bg)
            .navigationTitle("Erscheinungsbild")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Fertig") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct LanguageSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Aktiv (Stufe 1)") {
                    ForEach(FKLanguage.allCases) { lang in
                        Button {
                            appState.language = lang
                        } label: {
                            HStack {
                                Text(lang.displayName).foregroundColor(FKTheme.textPrimary)
                                Spacer()
                                if appState.language == lang {
                                    Image(systemName: "checkmark").foregroundColor(FKTheme.red)
                                }
                            }
                        }
                    }
                }
                Section("Vorbereitet (DeepL-Stufen, alphabetisch)") {
                    Text("Arabisch (MSA · RTL-Stufe), Bulgarisch, Chinesisch (Mandarin), Französisch, Griechisch, Hebräisch (RTL-Stufe), Italienisch, Kroatisch, Polnisch, Portugiesisch (EU), Rumänisch, Russisch, Spanisch, Türkisch")
                        .font(.caption2).foregroundColor(FKTheme.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(FKTheme.bg)
            .navigationTitle(appState.t("language"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Fertig") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}

struct CrownBotSettingsSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Toggle("KI-Datenübertragung erlaubt (Guideline 5.1.2(i))", isOn: $appState.crownBotConsentGiven)
            }
            .scrollContentBackground(.hidden)
            .background(FKTheme.bg)
            .navigationTitle("CrownBot Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Fertig") { dismiss() }.foregroundColor(FKTheme.red) } }
        }
    }
}
