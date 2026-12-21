import SwiftUI

@main
struct FitnessKindMemberAppEntry: App {
    @StateObject private var appState = FKAppState()

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(appState)
                .preferredColorScheme(appState.themeMode == "light" ? .light : (appState.themeMode == "dark" ? .dark : nil))
        }
    }
}

struct RootContainerView: View {
    @EnvironmentObject var appState: FKAppState

    var body: some View {
        ZStack {
            FKTheme.bg.ignoresSafeArea()
            if appState.isLoggedIn {
                MainShellView()
            } else {
                LoginView()
            }
        }
        .sheet(item: $appState.activeSheet) { dest in
            FKSheetRouterView(destination: dest)
                .environmentObject(appState)
                .preferredColorScheme(appState.themeMode == "light" ? .light : .dark)
        }
    }
}
