import SwiftUI

struct FKPasswordField: View {
    let placeholder: String
    @Binding var text: String
    let accessibilityId: String
    @State private var isRevealed: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            Group {
                if isRevealed {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                } else {
                    SecureField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
            }
            .foregroundColor(FKTheme.textPrimary)
            .accessibilityIdentifier(accessibilityId)

            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? "eye.slash" : "eye")
                    .foregroundColor(FKTheme.textSecondary)
                    .frame(width: 28, height: 28)
            }
            .accessibilityLabel(isRevealed ? "Passwort verbergen" : "Passwort anzeigen")
            .accessibilityIdentifier("\(accessibilityId)_eye")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(FKTheme.surface)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(FKTheme.border, lineWidth: 1))
        .cornerRadius(12)
    }
}

struct LoginView: View {
    @EnvironmentObject var appState: FKAppState
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMsg: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Spacer(minLength: 24)

                // FitnessKind Marken-Header (keine Emojis als UI-Symbole)
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(FKTheme.surface)
                            .frame(width: 78, height: 78)
                            .overlay(Circle().stroke(FKTheme.red, lineWidth: 2.5))
                        Image(systemName: "dumbbell.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(FKTheme.red)
                    }
                    Text("FitnessKind")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(FKTheme.textPrimary)
                    Text("MemberApp (iOS)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(FKTheme.textSecondary)
                }

                VStack(spacing: 12) {
                    TextField(appState.t("login_email"), text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .foregroundColor(FKTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(FKTheme.surface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(FKTheme.border, lineWidth: 1))
                        .cornerRadius(12)
                        .accessibilityIdentifier("login_email_input")

                    FKPasswordField(placeholder: appState.t("login_password"), text: $password, accessibilityId: "login_password_input")

                    Text(appState.t("pw_rules_hint"))
                        .font(.caption2)
                        .foregroundColor(FKTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let err = errorMsg {
                        Text(err)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(FKTheme.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        errorMsg = appState.signInWithCredentials(email: email, password: password)
                    } label: {
                        Text(appState.t("login_submit"))
                            .font(.headline.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(FKTheme.red)
                            .cornerRadius(14)
                    }
                    .accessibilityIdentifier("btn_login_submit")

                    Button {
                        appState.activeSheet = .passwordRescue
                    } label: {
                        Text(appState.t("login_forgot"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(FKTheme.textSecondary)
                            .padding(.vertical, 6)
                    }
                    .accessibilityIdentifier("btn_login_forgot")
                }
                .padding(16)
                .background(FKTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(FKTheme.border, lineWidth: 1))
                .cornerRadius(18)

                VStack(spacing: 10) {
                    Button {
                        appState.activeSheet = .register
                    } label: {
                        Text(appState.t("login_register"))
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(FKTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(FKTheme.surface)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(FKTheme.red, lineWidth: 1.5))
                            .cornerRadius(14)
                    }
                    .accessibilityIdentifier("btn_login_register")

                    Button {
                        appState.signInSynthetic(status: .guest)
                    } label: {
                        Text(appState.t("login_guest"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(FKTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                    }
                    .accessibilityIdentifier("btn_login_guest")
                }

                // Sprach- & Rechtstexte-Schnellzugriff
                HStack(spacing: 16) {
                    Button {
                        appState.activeSheet = .legalStudio
                    } label: {
                        Label("Hilfe & Rechtliches", systemImage: "doc.text")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(FKTheme.textSecondary)
                    }
                    .accessibilityIdentifier("btn_login_legal")

                    Button {
                        appState.language = (appState.language == .de) ? .en : .de
                    } label: {
                        Label(appState.language.displayName, systemImage: "globe")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(FKTheme.textSecondary)
                    }
                    .accessibilityIdentifier("btn_login_lang")
                }
                .padding(.top, 4)

                Text("Cloud: fitnessapp-c2e81 · Stand: \(appState.lastSyncTimestamp)")
                    .font(.caption2)
                    .foregroundColor(FKTheme.textSecondary.opacity(0.8))
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 18)
        }
        .background(FKTheme.bg.ignoresSafeArea())
    }
}

struct RegisterSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var pw: String = ""
    @State private var pwConfirm: String = ""
    @State private var infoMsg: String? = nil

    var validation: FKPasswordValidation {
        FKPasswordValidation.evaluate(pw, confirm: pwConfirm)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    TextField("Vor- und Nachname", text: $name)
                        .padding(12)
                        .background(FKTheme.surface)
                        .cornerRadius(12)
                        .accessibilityIdentifier("reg_name_input")

                    TextField("E-Mail-Adresse", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .padding(12)
                        .background(FKTheme.surface)
                        .cornerRadius(12)
                        .accessibilityIdentifier("reg_email_input")

                    FKPasswordField(placeholder: "Neues Passwort", text: $pw, accessibilityId: "reg_pw_input")
                    FKPasswordField(placeholder: "Passwort wiederholen", text: $pwConfirm, accessibilityId: "reg_pw_confirm")

                    VStack(alignment: .leading, spacing: 5) {
                        ruleRow("Mindestens 6 Zeichen", ok: validation.minLength)
                        ruleRow("Mindestens 1 Großbuchstabe", ok: validation.hasUpper)
                        ruleRow("Mindestens 1 Kleinbuchstabe", ok: validation.hasLower)
                        ruleRow("Mindestens 1 Zahl oder Sonderzeichen", ok: validation.hasNumberOrSymbol)
                        ruleRow("Wiederholung identisch", ok: validation.matchesConfirm)
                    }
                    .padding(12)
                    .background(FKTheme.surface)
                    .cornerRadius(12)

                    if let msg = infoMsg {
                        Text(msg)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(FKTheme.okGreen)
                    }

                    Button {
                        if validation.isValidForReset && email.contains("@") {
                            infoMsg = "Eingaben vollständig geprüft (Passwort-Regeln OK). Registrierung bereit."
                        } else {
                            infoMsg = "Bitte alle Passwort-Regeln und eine gültige E-Mail erfüllen."
                        }
                    } label: {
                        Text("Registrierung prüfen")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(validation.isValidForReset ? FKTheme.red : Color.gray.opacity(0.4))
                            .cornerRadius(14)
                    }
                    .accessibilityIdentifier("btn_reg_validate")
                }
                .padding(16)
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Neu registrieren")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen") { dismiss() }
                        .foregroundColor(FKTheme.red)
                }
            }
        }
    }

    private func ruleRow(_ text: String, ok: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "circle")
                .foregroundColor(ok ? FKTheme.okGreen : FKTheme.textSecondary)
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundColor(ok ? FKTheme.textPrimary : FKTheme.textSecondary)
        }
    }
}

struct PasswordRescueSheetView: View {
    @EnvironmentObject var appState: FKAppState
    @Environment(\.dismiss) var dismiss
    @State private var email: String = ""
    @State private var code: String = ""
    @State private var newPw: String = ""
    @State private var confirmPw: String = ""
    @State private var confirmMsg: String? = nil

    var validation: FKPasswordValidation {
        FKPasswordValidation.evaluate(newPw, confirm: confirmPw)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Selbst-Rettung per zeitlich begrenztem Einmal-Link oder Einmal-Code. Aus Sicherheitsgründen wird nie verraten, ob eine E-Mail-Adresse im System existiert.")
                        .font(.caption)
                        .foregroundColor(FKTheme.textSecondary)

                    TextField("Hinterlegte E-Mail-Adresse", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .padding(12)
                        .background(FKTheme.surface)
                        .cornerRadius(12)
                        .accessibilityIdentifier("rescue_email_input")

                    Button {
                        appState.requestPasswordRescue(email: email)
                    } label: {
                        Text("Einmal-Link / Code anfordern")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(FKTheme.red)
                            .cornerRadius(12)
                    }
                    .accessibilityIdentifier("btn_rescue_send")

                    if let status = appState.rescueStatusMessage {
                        Text(status)
                            .font(.caption)
                            .foregroundColor(FKTheme.okGreen)
                            .padding(10)
                            .background(FKTheme.surface)
                            .cornerRadius(10)
                    }

                    Divider().background(FKTheme.border)

                    Text("Neues Passwort mit Einmal-Code festlegen")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(FKTheme.textPrimary)

                    TextField("6-stelliger Einmal-Code", text: $code)
                        .keyboardType(.numberPad)
                        .padding(12)
                        .background(FKTheme.surface)
                        .cornerRadius(12)
                        .accessibilityIdentifier("rescue_code_input")

                    FKPasswordField(placeholder: "Neues Passwort", text: $newPw, accessibilityId: "rescue_new_pw")
                    FKPasswordField(placeholder: "Neues Passwort wiederholen", text: $confirmPw, accessibilityId: "rescue_confirm_pw")

                    Button {
                        if validation.isValidForReset && code.count >= 6 {
                            confirmMsg = "Neues Passwort geprüft. Alte Sitzungen auf anderen Geräten werden nach Abschluss beendet."
                        } else {
                            confirmMsg = "Bitte gültigen Einmal-Code und alle Passwort-Regeln beachten."
                        }
                    } label: {
                        Text("Passwort sicher zurücksetzen")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(validation.isValidForReset ? FKTheme.crimson : Color.gray.opacity(0.4))
                            .cornerRadius(12)
                    }
                    .accessibilityIdentifier("btn_rescue_apply")

                    if let c = confirmMsg {
                        Text(c).font(.caption).foregroundColor(FKTheme.textSecondary)
                    }
                }
                .padding(16)
            }
            .background(FKTheme.bg.ignoresSafeArea())
            .navigationTitle("Passwort-Rettung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen") { dismiss() }
                        .foregroundColor(FKTheme.red)
                }
            }
        }
    }
}
