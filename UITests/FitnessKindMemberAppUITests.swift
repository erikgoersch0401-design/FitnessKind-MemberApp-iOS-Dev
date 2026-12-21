import XCTest

final class FitnessKindMemberAppUITests: XCTestCase {
    private var seq = 0
    private var outDir: URL!
    private var logEntries: [[String: Any]] = []
    private var deviceLabel: String = "iOS-Simulator"

    override func setUpWithError() throws {
        continueAfterFailure = true
        let envDir = ProcessInfo.processInfo.environment["FK_IOS_SHOT_DIR"] ?? "/tmp/fk_ios_shots"
        deviceLabel = ProcessInfo.processInfo.environment["FK_IOS_DEVICE_TAG"] ?? "iPhone"
        outDir = URL(fileURLWithPath: envDir, isDirectory: true)
        try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if !logEntries.isEmpty {
            let logUrl = outDir.appendingPathComponent("walkthrough_log_\(deviceLabel).json")
            if let data = try? JSONSerialization.data(withJSONObject: logEntries, options: [.prettyPrinted]) {
                try? data.write(to: logUrl)
            }
        }
    }

    private func snap(_ folder: String, _ screen: String, _ role: String, _ state: String, path: String, ok: Bool = true, note: String = "") {
        seq += 1
        let num = String(format: "%03d", seq)
        let fname = "\(num)_\(folder)_\(screen)_\(state)_\(role)_\(deviceLabel)_iOS-b1.png"
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = fname
        attachment.lifetime = .keepAlways
        add(attachment)

        let subDir = outDir.appendingPathComponent(folder, isDirectory: true)
        try? FileManager.default.createDirectory(at: subDir, withIntermediateDirectories: true)
        try? screenshot.pngRepresentation.write(to: subDir.appendingPathComponent(fname))

        logEntries.append([
            "seq": seq,
            "folder": folder,
            "filename": fname,
            "screen": screen,
            "role": role,
            "state": state,
            "clickPath": path,
            "device": deviceLabel,
            "status": ok ? "reached" : "error",
            "note": note
        ])
    }

    private func tapIfExists(_ element: XCUIElement, wait: TimeInterval = 3.0) -> Bool {
        guard element.waitForExistence(timeout: wait) else { return false }
        element.tap()
        Thread.sleep(forTimeInterval: 0.45)
        return true
    }

    func testFullMemberAppWalkthrough() throws {
        // 1. Login, Registrierung, Passwort-Rettung & Rechtstexte (Gast)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestWalkthrough"]
        app.launch()
        Thread.sleep(forTimeInterval: 0.8)
        snap("00_Start_Anmeldung", "Login-Start", "Gast", "Geladen", path: "App-Start")

        if tapIfExists(app.buttons["btn_login_register"]) {
            snap("00_Start_Anmeldung", "Registrierung-Passwort-Regeln", "Gast", "Geoeffnet", path: "Login -> Neu registrieren")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        if tapIfExists(app.buttons["btn_login_forgot"]) {
            _ = tapIfExists(app.buttons["btn_rescue_send"])
            snap("00_Start_Anmeldung", "Passwort-Rettung", "Gast", "Geoeffnet", path: "Login -> Passwort vergessen")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        if tapIfExists(app.buttons["btn_login_legal"]) {
            snap("13_Hilfe_Rechtstexte", "Mein-Fitnessstudio-Rechtstexte", "Gast", "Geoeffnet", path: "Login -> Hilfe & Rechtliches")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // 2. Gast-Zugang -> Community-Sperre pruefen
        if tapIfExists(app.buttons["btn_login_guest"]) {
            snap("01_Home", "Home-Gast", "Gast", "Geladen", path: "Login -> Als Gast fortfahren")
            if tapIfExists(app.buttons["nav_tab_community"]) {
                snap("14_Rollen_Zustaende", "Community-Gast-Sperre", "Gast", "Gesperrt", path: "Gast -> Community")
            }
        }
        app.terminate()

        // 3. Vollstaendiger Durchlauf als aktives Mitglied
        app.launchArguments = ["-UITestWalkthrough", "-UITestStartMember"]
        app.launch()
        Thread.sleep(forTimeInterval: 0.8)
        snap("01_Home", "Home-Uebersicht", "Mitglied", "Geladen", path: "Start -> Home")

        // Kurse & Challenges
        if tapIfExists(app.buttons["home_card_courses"]) {
            snap("10_Kurse_Challenges", "Kurse-und-Challenges", "Mitglied", "Geoeffnet", path: "Home -> Kurse & Challenges")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // Studios
        if tapIfExists(app.buttons["home_card_studios"]) {
            snap("11_Studios_CheckIn", "Studios-Liste", "Mitglied", "Geoeffnet", path: "Home -> Studios")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // Nachrichten (Kundenservice ueber Deine Freunde!)
        if tapIfExists(app.buttons["home_card_messages"]) {
            let hasSupport = app.otherElements["messages_customer_service_section"].exists || app.staticTexts["Kundenservice"].exists
            snap("08_Nachrichten", "Nachrichten-Kundenservice-Oben", "Mitglied", hasSupport ? "Geladen" : "Fehlt", path: "Home -> Nachrichten", ok: hasSupport)
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // Bezahlung (nur Anzeige)
        if tapIfExists(app.buttons["home_card_payments"]) {
            snap("11_Studios_CheckIn", "Bezahlung-Anzeige", "Mitglied", "Geoeffnet", path: "Home -> Bezahlung")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // Profilbild & BitMe
        if tapIfExists(app.buttons["home_card_bitme"]) {
            snap("12_Profil_BitMe", "Profilbild-und-BitMe", "Mitglied", "Geoeffnet", path: "Home -> Profilbild & BitMe")
            _ = tapIfExists(app.buttons["Schließen"])
        }

        // Training Tab
        if tapIfExists(app.buttons["nav_tab_training"]) {
            snap("02_Training", "Training-Uebersicht", "Mitglied", "Geladen", path: "Unten -> Training")
        }

        // Community Tab: Feed -> Swipe -> Moments -> Swipe -> Mein Bereich + Plus-Menue + Iron Soul + C.Map
        if tapIfExists(app.buttons["nav_tab_community"]) {
            snap("03_Community", "Community-Feed", "Mitglied", "Geladen", path: "Unten -> Community")

            // Horizontales Swipen Feed -> Moments
            app.swipeLeft()
            Thread.sleep(forTimeInterval: 0.6)
            snap("03_Community", "Community-Moments-Swipe", "Mitglied", "Per-Swipe-Geladen", path: "Community -> Wisch links -> Moments")

            // Horizontales Swipen Moments -> Mein Bereich
            app.swipeLeft()
            Thread.sleep(forTimeInterval: 0.6)
            snap("07_Mein-Bereich", "Mein-Bereich-Swipe", "Mitglied", "Per-Swipe-Geladen", path: "Community -> Wisch links -> Mein Bereich")

            // Plus-Menue -> Iron Soul oben
            if tapIfExists(app.buttons["left_nav_plus"]) {
                snap("03_Community", "Plus-Menue-Iron-Soul-Oben", "Mitglied", "Geoeffnet", path: "Community -> Plus-Knopf")
                if tapIfExists(app.buttons["btn_plus_iron_soul"]) {
                    snap("05_Iron-Soul", "Iron-Soul-Swipe-Karte", "Mitglied", "Geoeffnet", path: "Community -> Plus -> Iron Soul")
                    _ = tapIfExists(app.buttons["Schließen"])
                }
            }

            // Community Map (C.Map)
            if tapIfExists(app.buttons["left_nav_map"]) {
                snap("04_Community-Map", "Community-Map-Ansicht", "Mitglied", "Geoeffnet", path: "Community -> C.Map")
                _ = tapIfExists(app.buttons["Schließen"])
            }
        }

        // CrownBot Tab
        if tapIfExists(app.buttons["nav_tab_crownbot"]) {
            snap("06_CrownBot", "CrownBot-Start", "Mitglied", "Geladen", path: "Unten -> CrownBot")
        }

        // Menue & Kontoloeschung (sicher abbrechen)
        if tapIfExists(app.buttons["btn_topbar_menu"]) {
            snap("09_Einstellungen", "Hauptmenue", "Mitglied", "Geoeffnet", path: "Topbar -> Menue")
            if tapIfExists(app.buttons["menu_delete_account"]) {
                snap("09_Einstellungen", "Konto-Loeschen-Dialog", "Mitglied", "Abgebrochen-Sicher", path: "Menue -> Konto loeschen")
                _ = tapIfExists(app.buttons["btn_delete_cancel_safe"])
            }
        }
        app.terminate()

        // 4. Rollenpruefung: Mitarbeiter (sieht Kundenservice NICHT!)
        app.launchArguments = ["-UITestWalkthrough", "-UITestStartStaff"]
        app.launch()
        Thread.sleep(forTimeInterval: 0.6)
        if tapIfExists(app.buttons["home_card_messages"]) {
            let supportHidden = !app.otherElements["messages_customer_service_section"].exists
            snap("14_Rollen_Zustaende", "Mitarbeiter-Ohne-Kundenservice", "Mitarbeiter", supportHidden ? "OK" : "Fehler", path: "Mitarbeiter -> Nachrichten", ok: supportHidden)
            _ = tapIfExists(app.buttons["Schließen"])
        }
        app.terminate()

        // 5. Sprachpruefung: Englisch (Planung 4 Stufe 1)
        app.launchArguments = ["-UITestWalkthrough", "-UITestStartMember", "-UITestLang", "en"]
        app.launch()
        Thread.sleep(forTimeInterval: 0.6)
        snap("15_Sprachen_Groessen", "Home-English-Mode", "Mitglied", "EN-Aktiv", path: "Sprache -> English")
        app.terminate()
    }
}
