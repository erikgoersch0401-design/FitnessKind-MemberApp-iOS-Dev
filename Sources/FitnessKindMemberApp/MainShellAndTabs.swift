import SwiftUI

struct MainShellView: View {
    @EnvironmentObject var appState: FKAppState

    var body: some View {
        VStack(spacing: 0) {
            // Einheitliche FitnessKind Topbar mit roter Trennlinie (respektiert Dynamic Island & Notch via Safe Area)
            HStack {
                Button {
                    appState.activeSheet = .menu
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(FKTheme.textPrimary)
                        .frame(width: 40, height: 40)
                }
                .accessibilityIdentifier("btn_topbar_menu")

                Spacer()

                HStack(spacing: 6) {
                    Image(systemName: "dumbbell.fill")
                        .foregroundColor(FKTheme.red)
                        .font(.system(size: 16, weight: .bold))
                    Text("FitnessKind")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundColor(FKTheme.textPrimary)
                }

                Spacer()

                Button {
                    appState.activeSheet = .profileSettings
                } label: {
                    ZStack {
                        Circle()
                            .fill(FKTheme.surface)
                            .frame(width: 34, height: 34)
                            .overlay(Circle().stroke(FKTheme.red, lineWidth: 1.5))
                        Text(appState.session?.initials ?? "FK")
                            .font(.caption.weight(.bold))
                            .foregroundColor(FKTheme.textPrimary)
                    }
                }
                .accessibilityIdentifier("btn_topbar_profile")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(FKTheme.bg)

            Rectangle().fill(FKTheme.red).frame(height: 1.5)

            // Aktiver Hauptbereich (Home | Training | Community | CrownBot)
            Group {
                switch appState.selectedTab {
                case .home:
                    HomeTabView()
                case .training:
                    TrainingTabView()
                case .community:
                    CommunityTabView()
                case .crownBot:
                    CrownBotTabView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Rectangle().fill(FKTheme.red).frame(height: 1.5)

            // Untere 4-Tab-Navigation (1:1 Android)
            HStack(spacing: 0) {
                tabButton(.home, title: appState.t("tab_home"), icon: "house.fill", id: "nav_tab_home")
                tabButton(.training, title: appState.t("tab_training"), icon: "figure.strengthtraining.traditional", id: "nav_tab_training")
                tabButton(.community, title: appState.t("tab_community"), icon: "person.2.fill", id: "nav_tab_community")
                tabButton(.crownBot, title: appState.t("tab_crownbot"), icon: "crown.fill", id: "nav_tab_crownbot")
            }
            .padding(.top, 8)
            .padding(.bottom, 6)
            .background(FKTheme.bg)
        }
        .background(FKTheme.bg.ignoresSafeArea())
    }

    private func tabButton(_ tab: FKMainTab, title: String, icon: String, id: String) -> some View {
        let active = appState.selectedTab == tab
        return Button {
            appState.plusMenuOpen = false
            appState.selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.caption2.weight(active ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundColor(active ? FKTheme.red : FKTheme.textSecondary)
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier(id)
    }
}

struct HomeTabView: View {
    @EnvironmentObject var appState: FKAppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // Status- & Rollenkarte (Rolle strikt aus accountStatus)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Willkommen, \(appState.session?.displayName ?? "Gast")")
                                .font(.title3.weight(.bold))
                                .foregroundColor(FKTheme.textPrimary)
                            Text("Status: \(appState.session?.accountStatus.labelDe ?? "Gast") (accountStatus: \(appState.session?.accountStatus.rawValue ?? "guest"))")
                                .font(.caption)
                                .foregroundColor(FKTheme.textSecondary)
                        }
                        Spacer()
                        Text(appState.session?.accountStatus.labelDe ?? "Gast")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(FKTheme.crimson.opacity(0.25))
                            .overlay(Capsule().stroke(FKTheme.red, lineWidth: 1))
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                    Text("Quelle: \(appState.syncSourceLabel) · Stand: \(appState.lastSyncTimestamp)")
                        .font(.caption2)
                        .foregroundColor(FKTheme.textSecondary)
                }
                .padding(14)
                .background(FKTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(FKTheme.border, lineWidth: 1))
                .cornerRadius(16)

                if let err = appState.cloudErrorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "wifi.exclamationmark")
                            .foregroundColor(FKTheme.warnAmber)
                        Text(err)
                            .font(.caption)
                            .foregroundColor(FKTheme.textPrimary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(FKTheme.surface)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(FKTheme.warnAmber, lineWidth: 1))
                    .cornerRadius(12)
                }

                // Schnellzugriffe (1:1 Android/WebApp)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    quickCard(title: appState.t("courses_challenges"), sub: "\(appState.courses.count) Einträge", icon: "flame.fill", id: "home_card_courses") {
                        appState.activeSheet = .coursesChallenges
                    }
                    quickCard(title: appState.t("studios"), sub: "\(appState.studios.count) Standorte", icon: "building.2.fill", id: "home_card_studios") {
                        appState.activeSheet = .studios
                    }
                    quickCard(title: appState.t("messages"), sub: appState.session?.accountStatus.canSeeCustomerService == true ? "Kundenservice + Freunde" : "Freunde & Gruppen", icon: "bubble.left.and.bubble.right.fill", id: "home_card_messages") {
                        appState.activeSheet = .messages
                    }
                    quickCard(title: appState.t("payments"), sub: "Anzeige & Beitreten", icon: "creditcard.fill", id: "home_card_payments") {
                        appState.activeSheet = .payments
                    }
                    quickCard(title: appState.t("profile_bitme"), sub: "Profil & Avatar", icon: "person.crop.circle.fill", id: "home_card_bitme") {
                        appState.activeSheet = .bitMe
                    }
                    quickCard(title: appState.t("legal_studio"), sub: "Impressum, DSGVO, AGB", icon: "doc.plaintext.fill", id: "home_card_legal") {
                        appState.activeSheet = .legalStudio
                    }
                }
            }
            .padding(14)
        }
    }

    private func quickCard(title: String, sub: String, icon: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(FKTheme.red)
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(FKTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                Text(sub)
                    .font(.caption2)
                    .foregroundColor(FKTheme.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .background(FKTheme.card)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
            .cornerRadius(14)
        }
        .accessibilityIdentifier(id)
    }
}

struct TrainingTabView: View {
    @EnvironmentObject var appState: FKAppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Training")
                    .font(.title2.weight(.heavy))
                    .foregroundColor(FKTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .center)

                trainingRow(title: "Meine Trainingspläne", subtitle: "Synchron mit Cloud (training_plans) · Stand: \(appState.lastSyncTimestamp)", icon: "list.bullet.clipboard")
                trainingRow(title: "Trainingskalender", subtitle: "Wochen- und Tagesplanung ohne Doppelpflege", icon: "calendar")
                trainingRow(title: "Workout-Historie", subtitle: "Abgeschlossene Einheiten & CrownBot-Auswertung", icon: "chart.line.uptrend.xyaxis")
                trainingRow(title: "Kurse & Challenges", subtitle: "\(appState.courses.count) Einträge verfügbar", icon: "trophy.fill")
                    .onTapGesture { appState.activeSheet = .coursesChallenges }
            }
            .padding(14)
        }
    }

    private func trainingRow(title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(FKTheme.red)
                .frame(width: 36, height: 36)
                .background(FKTheme.surface)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.bold)).foregroundColor(FKTheme.textPrimary)
                Text(subtitle).font(.caption).foregroundColor(FKTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(FKTheme.textSecondary)
        }
        .padding(14)
        .background(FKTheme.card)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
        .cornerRadius(14)
    }
}

struct CrownBotTabView: View {
    @EnvironmentObject var appState: FKAppState
    @State private var promptInput: String = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Text("CrownBot")
                    .font(.title2.weight(.heavy))
                    .foregroundColor(FKTheme.textPrimary)
                Spacer()
                Button {
                    appState.activeSheet = .crownBotSettings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(FKTheme.textSecondary)
                        .frame(width: 34, height: 34)
                }
                .accessibilityIdentifier("btn_crownbot_settings")
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)

            ScrollView {
                VStack(spacing: 14) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 42))
                        .foregroundColor(FKTheme.red)
                        .padding(.top, 20)

                    Text("Willkommen bei CrownBot")
                        .font(.headline.weight(.bold))
                        .foregroundColor(FKTheme.textPrimary)

                    Text("Dein persönlicher FitnessKind-Trainingsassistent. Keine fremden oder privaten Chat-Verläufe sichtbar.")
                        .font(.caption)
                        .foregroundColor(FKTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    if !appState.crownBotConsentGiven {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("KI-Datenschutzhinweis (Apple Guideline 5.1.2(i))")
                                .font(.caption.weight(.bold))
                                .foregroundColor(FKTheme.textPrimary)
                            Text("Nachrichten an CrownBot werden zur Antwort-Erstellung an den konfigurierten KI-Dienst übertragen. Du kannst die Zustimmung jederzeit in den CrownBot-Einstellungen widerrufen.")
                                .font(.caption2)
                                .foregroundColor(FKTheme.textSecondary)
                            Button {
                                appState.crownBotConsentGiven = true
                            } label: {
                                Text("Einverstanden & CrownBot aktivieren")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(FKTheme.red)
                                    .cornerRadius(10)
                            }
                            .accessibilityIdentifier("btn_crownbot_consent")
                        }
                        .padding(12)
                        .background(FKTheme.card)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.red.opacity(0.6), lineWidth: 1))
                        .cornerRadius(14)
                        .padding(.horizontal, 14)
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Frage zu Training oder Ernährung...", text: $promptInput)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(FKTheme.surface)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(FKTheme.border, lineWidth: 1))
                    .cornerRadius(20)
                    .disabled(!appState.crownBotConsentGiven)
                Button {
                    promptInput = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(appState.crownBotConsentGiven ? FKTheme.red : FKTheme.textSecondary)
                }
                .disabled(!appState.crownBotConsentGiven)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
    }
}
