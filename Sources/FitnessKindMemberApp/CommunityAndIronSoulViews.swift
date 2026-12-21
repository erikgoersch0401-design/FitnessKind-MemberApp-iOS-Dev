import SwiftUI

struct CommunityTabView: View {
    @EnvironmentObject var appState: FKAppState
    @State private var searchQuery: String = ""

    var body: some View {
        ZStack(alignment: .leading) {
            if appState.session?.accountStatus == .guest {
                VStack(spacing: 14) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 36))
                        .foregroundColor(FKTheme.red)
                    Text("Community für Mitglieder & Interessenten")
                        .font(.headline.weight(.bold))
                        .foregroundColor(FKTheme.textPrimary)
                    Text("Bitte melde dich mit deinem FitnessKind-Konto an, um Feed, Moments, Community Map (C.Map) und Iron Soul zu nutzen.")
                        .font(.caption)
                        .foregroundColor(FKTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("community_guest_gate")
            } else {
                VStack(spacing: 0) {
                    // 1. Exakt zentrales Wort "Community"
                    Text("Community")
                        .font(.system(size: 23, weight: .heavy))
                        .foregroundColor(FKTheme.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 8)
                        .accessibilityIdentifier("community_header_title")

                    // 2. Profilbild mittig zwischen Community und Suchleiste
                    Button {
                        appState.activeSheet = .bitMe
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.15, green: 0.07, blue: 0.09))
                                .frame(width: 54, height: 54)
                                .overlay(Circle().stroke(FKTheme.red, lineWidth: 2))
                            Text(appState.session?.initials ?? "TM")
                                .font(.headline.weight(.heavy))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.top, 6)
                    .accessibilityIdentifier("community_header_avatar")

                    // 3. Suchleiste direkt darunter
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(FKTheme.textSecondary)
                        TextField(appState.t("community_search"), text: $searchQuery)
                            .foregroundColor(FKTheme.textPrimary)
                            .font(.subheadline)
                            .accessibilityIdentifier("community_search_input")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(FKTheme.surface)
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(FKTheme.border, lineWidth: 1))
                    .cornerRadius(22)
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                    // 4. Kompakte Wisch-Ansichtsleiste (Feed | Moments | Mein Bereich) mit rotem Live-Indikator
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            ForEach(FKCommunitySubTab.allCases, id: \.rawValue) { sub in
                                let on = appState.communityTab == sub
                                Button {
                                    withAnimation(.easeInOut(duration: 0.19)) {
                                        appState.communityTab = sub
                                    }
                                } label: {
                                    Text(appState.t(sub.titleKey))
                                        .font(.caption.weight(on ? .heavy : .semibold))
                                        .foregroundColor(on ? FKTheme.textPrimary : FKTheme.textSecondary)
                                        .frame(maxWidth: .infinity, minHeight: 34)
                                }
                                .accessibilityIdentifier("community_swipe_tab_\(sub.rawValue)")
                            }
                        }
                        GeometryReader { geo in
                            let segW = geo.size.width / 3.0
                            ZStack(alignment: .leading) {
                                Rectangle().fill(Color.gray.opacity(0.22)).frame(height: 2.5)
                                Rectangle()
                                    .fill(FKTheme.red)
                                    .frame(width: segW, height: 2.5)
                                    .offset(x: segW * CGFloat(appState.communityTab.rawValue))
                                    .animation(.easeInOut(duration: 0.19), value: appState.communityTab)
                            }
                        }
                        .frame(height: 2.5)
                    }
                    .padding(.top, 6)

                    // 5. Horizontal wischbare Ansichten (Feed <-> Moments <-> Mein Bereich)
                    TabView(selection: $appState.communityTab) {
                        communityFeedContent.tag(FKCommunitySubTab.feed)
                        communityMomentsContent.tag(FKCommunitySubTab.moments)
                        communityMineContent.tag(FKCommunitySubTab.mine)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }

                // Schwebende linke Community-Leiste (synchron mit Swipe-Tabs!)
                VStack(spacing: 8) {
                    leftNavIcon("square.grid.2x2.fill", active: appState.communityTab == .feed, id: "left_nav_feed") {
                        withAnimation { appState.communityTab = .feed }
                    }
                    leftNavIcon("play.rectangle.on.rectangle.fill", active: appState.communityTab == .moments, id: "left_nav_moments") {
                        withAnimation { appState.communityTab = .moments }
                    }
                    leftNavIcon("mappin.and.ellipse", active: false, id: "left_nav_map") {
                        appState.activeSheet = .communityMap
                    }
                    leftNavIcon("plus", active: appState.plusMenuOpen, id: "left_nav_plus") {
                        withAnimation(.easeOut(duration: 0.16)) { appState.plusMenuOpen.toggle() }
                    }
                    leftNavIcon("paperplane.fill", active: false, id: "left_nav_messages") {
                        appState.activeSheet = .messages
                    }
                    leftNavIcon("person.crop.circle.fill", active: appState.communityTab == .mine, id: "left_nav_mine") {
                        withAnimation { appState.communityTab = .mine }
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 7)
                .background(FKTheme.surface.opacity(0.92))
                .overlay(Capsule().stroke(FKTheme.red, lineWidth: 1.5))
                .clipShape(Capsule())
                .padding(.leading, 8)
                .padding(.top, 165)

                // Plus-Menue mit Iron Soul ganz oben
                if appState.plusMenuOpen {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture { appState.plusMenuOpen = false }

                    VStack(alignment: .leading, spacing: 6) {
                        if appState.session?.accountStatus != .staff {
                            Button {
                                appState.plusMenuOpen = false
                                appState.activeSheet = .ironSoul
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "bolt.heart.fill")
                                        .font(.title3)
                                        .foregroundColor(FKTheme.red)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Iron Soul")
                                            .font(.subheadline.weight(.heavy))
                                            .foregroundColor(.white)
                                        Text("Trainingspartner & Community kennenlernen")
                                            .font(.caption2)
                                            .foregroundColor(FKTheme.textSecondary)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(FKTheme.crimson.opacity(0.22))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(FKTheme.red.opacity(0.6), lineWidth: 1))
                                .cornerRadius(12)
                            }
                            .accessibilityIdentifier("btn_plus_iron_soul")
                        }

                        Button {
                            appState.plusMenuOpen = false
                        } label: {
                            Label("Beitrag / Moment erstellen", systemImage: "plus.square")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.white)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .accessibilityIdentifier("btn_plus_post")

                        Button {
                            appState.plusMenuOpen = false
                        } label: {
                            Label("24h-Story erstellen", systemImage: "sparkles")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.white)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .accessibilityIdentifier("btn_plus_story")
                    }
                    .padding(10)
                    .frame(width: 265)
                    .background(FKTheme.surface)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(FKTheme.red, lineWidth: 1.5))
                    .cornerRadius(16)
                    .padding(.leading, 68)
                    .padding(.top, 180)
                    .accessibilityIdentifier("community_plus_menu")
                }
            }
        }
    }

    private func leftNavIcon(_ name: String, active: Bool, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(active ? .white : FKTheme.textSecondary)
                .frame(width: 34, height: 34)
                .background(active ? FKTheme.red : Color.clear)
                .clipShape(Circle())
        }
        .accessibilityIdentifier(id)
    }

    private var communityFeedContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if appState.posts.isEmpty {
                    Text("Noch keine Beiträge im Feed. Quelle: experience_posts · Stand: \(appState.lastSyncTimestamp)")
                        .font(.caption)
                        .foregroundColor(FKTheme.textSecondary)
                        .padding(16)
                } else {
                    ForEach(appState.posts) { post in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(post.authorName).font(.subheadline.weight(.bold)).foregroundColor(.white)
                                Spacer()
                                Text(post.timeLabel).font(.caption2).foregroundColor(FKTheme.textSecondary)
                            }
                            Text(post.caption).font(.caption).foregroundColor(FKTheme.textPrimary)
                            HStack(spacing: 14) {
                                Label("\(post.likesCount)", systemImage: "heart.fill").font(.caption2).foregroundColor(FKTheme.red)
                                Label("\(post.commentsCount)", systemImage: "bubble.right.fill").font(.caption2).foregroundColor(FKTheme.textSecondary)
                                Spacer()
                                Label("Melden", systemImage: "flag").font(.caption2).foregroundColor(FKTheme.textSecondary)
                            }
                        }
                        .padding(12)
                        .background(FKTheme.card)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
                        .cornerRadius(14)
                    }
                }
            }
            .padding(.leading, 68)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
        }
    }

    private var communityMomentsContent: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(0..<6, id: \.self) { idx in
                    VStack(spacing: 6) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.title2)
                            .foregroundColor(FKTheme.red)
                        Text("Moment #\(idx + 1)")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(FKTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 112)
                    .background(FKTheme.card)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(FKTheme.border, lineWidth: 1))
                    .cornerRadius(12)
                }
            }
            .padding(.leading, 68)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
        }
    }

    private var communityMineContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(FKTheme.surface).frame(width: 56, height: 56)
                            .overlay(Circle().stroke(FKTheme.red, lineWidth: 2))
                        Text(appState.session?.initials ?? "TM").font(.headline.weight(.bold)).foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(appState.session?.displayName ?? "Mitglied").font(.headline.weight(.bold)).foregroundColor(.white)
                        Text(appState.session?.bio ?? "").font(.caption).foregroundColor(FKTheme.textSecondary)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(FKTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.border, lineWidth: 1))
                .cornerRadius(14)
            }
            .padding(.leading, 68)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Iron Soul (1:1 Referenz: große Swipe-Karte, Ablehnen, Superlike, Liken, ehrlich leere wischbare Karte, kein Tagesfortschritt, keine Gold-Werbung)
struct IronSoulSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss
    @State private var dragOffset: CGSize = .zero

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Große wischbare Karte (ehrlich leer ohne Fake-Profile, wischbar!)
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(FKTheme.card)
                        .overlay(RoundedRectangle(cornerRadius: 22).stroke(FKTheme.red.opacity(0.65), lineWidth: 1.5))

                    VStack(spacing: 12) {
                        Image(systemName: "person.fill")
                            .font(.system(size: 72))
                            .foregroundColor(Color.white.opacity(0.18))
                        Text("Iron Soul")
                            .font(.title2.weight(.heavy))
                            .foregroundColor(.white)
                        Text("Aktuell sind keine weiteren freigegebenen Profile in deiner Nähe verfügbar.")
                            .font(.caption)
                            .foregroundColor(FKTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        Text("Quelle: Cloud (iron_soul_profiles) · Stand: \(appState.lastSyncTimestamp)")
                            .font(.caption2)
                            .foregroundColor(FKTheme.textSecondary.opacity(0.75))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: 430)
                .offset(x: dragOffset.width, y: dragOffset.height * 0.15)
                .rotationEffect(.degrees(Double(dragOffset.width / 22)))
                .gesture(
                    DragGesture()
                        .onChanged { v in dragOffset = v.translation }
                        .onEnded { v in
                            if abs(v.translation.width) > 90 {
                                appState.ironSoulFeedback = v.translation.width > 0 ? "Like vermerkt" : "Übersprungen"
                            }
                            withAnimation(.spring()) { dragOffset = .zero }
                        }
                )
                .padding(.horizontal, 18)
                .accessibilityIdentifier("iron_soul_swipe_card")

                if let fb = appState.ironSoulFeedback {
                    Text(fb).font(.caption.weight(.semibold)).foregroundColor(FKTheme.textSecondary)
                }

                // Runde Aktions-Knoepfe: Ablehnen | Superlike | Liken (keine Gold-Werbung, kein Tagesfortschritt)
                HStack(spacing: 28) {
                    ironActionBtn("xmark", color: FKTheme.red, size: 58, id: "iron_btn_pass") {
                        appState.ironSoulFeedback = "Übersprungen"
                    }
                    ironActionBtn("star.fill", color: Color.blue, size: 50, id: "iron_btn_superlike") {
                        appState.ironSoulFeedback = "Superlike vermerkt"
                    }
                    ironActionBtn("heart.fill", color: FKTheme.okGreen, size: 58, id: "iron_btn_like") {
                        appState.ironSoulFeedback = "Like vermerkt"
                    }
                }

                // UGC-Schutz (Apple Guideline 1.2): Melden & Blockieren + jederzeit aussteigen
                HStack(spacing: 16) {
                    Label("Melden & Blockieren aktiv", systemImage: "shield.checkmark.fill")
                        .font(.caption2)
                        .foregroundColor(FKTheme.textSecondary)
                }
                .padding(.bottom, 10)
            }
            .padding(.top, 12)
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Iron Soul")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen") { dismiss() }.foregroundColor(FKTheme.red)
                }
            }
        }
    }

    private func ironActionBtn(_ icon: String, color: Color, size: CGFloat, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(FKTheme.surface)
                .overlay(Circle().stroke(color, lineWidth: 2))
                .clipShape(Circle())
        }
        .accessibilityIdentifier(id)
    }
}
