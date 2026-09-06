import SwiftUI

struct MicrosoftTeamsSettingsCard: View {
    let language: AppLanguage
    let connectionState: MicrosoftConnectionState
    let isCalendarConnected: Bool
    let usesNativeAuth: Bool
    let isCLIInstalled: Bool
    let operation: MicrosoftTeamsOperation
    let presenceStatusText: String
    @Binding var isPresenceEnabled: Bool
    let onInstallCLI: () -> Void
    let onConnect: () -> Void
    let onResetSetup: () -> Void
    let onSignOut: () -> Void
    private var text: AppText { AppText(language: language) }

    var body: some View {
        VStack(spacing: 8) {
            if !usesNativeAuth {
                cliRow
            }
            accountRow
            automationRow
        }
        .help(text.s(
            "Teams status uses your work or school account through browser sign-in. Organization policies can require approval. Local call controls work without a Microsoft connection.",
            "Teams 상태는 회사 또는 학교 계정으로 브라우저에서 로그인합니다. 조직 정책에 따라 승인이 필요할 수 있습니다. 통화 보호는 Microsoft 연결 없이 사용할 수 있습니다."
        ))
    }

    private var cliRow: some View {
        settingsRow(symbol: "terminal") {
            VStack(alignment: .leading, spacing: 2) {
                Text(text.s("Microsoft sign-in helper", "Microsoft 로그인 도구"))
                    .font(.system(size: 13, weight: .semibold))
                    .help(text.teamsCLIName)
                if !isCLIInstalled {
                    Text(text.teamsCLIRequired)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            if operation == .installingCLI {
                workingLabel(text.teamsInstallingCLI)
            } else if isCLIInstalled {
                statusLabel(text.installed, symbol: "checkmark.circle.fill", color: .green)
            } else {
                Button(text.install, action: onInstallCLI)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled(operation.isActive)
            }
        }
    }

    private var accountRow: some View {
        settingsRow(symbol: "person.crop.circle") {
            VStack(alignment: .leading, spacing: 2) {
                Text(text.teamsMicrosoftAccount)
                    .font(.system(size: 13, weight: .semibold))
                Text(accountSubtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            if operation == .settingUp {
                workingLabel(text.s("One-time setup", "1회 설정 중"))
            } else if operation == .signingIn {
                workingLabel(text.teamsSigningIn)
            } else if operation == .signingOut {
                workingLabel(text.teamsSigningOut)
            } else if connectionState.isConnected {
                Button(text.signOut, action: onSignOut)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            } else {
                HStack(spacing: 6) {
                    if usesNativeAuth {
                        Button(text.s("Set up again", "다시 설정"), action: onResetSetup)
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .disabled(operation.isActive)
                            .help(text.s("Use only if the personal sign-in app was deleted. This does not override organization policy.", "개인 로그인 앱이 삭제된 경우 사용하세요. 조직 정책을 변경하지 않습니다."))
                    }

                    Button(text.signIn, action: onConnect)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .disabled(!canSignIn || operation.isActive)
                }
            }
        }
    }

    private var automationRow: some View {
        settingsRow(symbol: "person.crop.circle.badge.clock") {
            VStack(alignment: .leading, spacing: 2) {
                Text(text.teamsMeetingBusy)
                    .font(.system(size: 13, weight: .semibold))
                Text(automationSubtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle(text.teamsMeetingBusy, isOn: $isPresenceEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .disabled(
                    operation.isActive ||
                        (!isPresenceEnabled && (!connectionState.isConnected || !isCalendarConnected))
                )
                .help(text.teamsBusyHelp)
        }
    }

    private func settingsRow<Content: View>(
        symbol: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 22)

            content()
        }
        .frame(minHeight: 42)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .menuSurface()
    }

    private func workingLabel(_ title: String) -> some View {
        HStack(spacing: 6) {
            ProgressView()
                .controlSize(.small)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }

    private func statusLabel(_ title: String, symbol: String, color: Color) -> some View {
        Label(title, systemImage: symbol)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(color)
    }

    private var canSignIn: Bool {
        usesNativeAuth || isCLIInstalled
    }

    private var accountSubtitle: String {
        switch connectionState {
        case .missingSetup:
            return isCLIInstalled ? text.teamsSignedOut : text.teamsInstallFirst
        case .signedOut:
            return text.teamsSignedOut
        case .failed:
            return text.teamsConnectionCheckFailed
        case .connected(let account):
            return account ?? text.connected
        }
    }

    private var automationSubtitle: String {
        guard connectionState.isConnected else {
            return isPresenceEnabled ? text.teamsResumeAfterSignIn : text.teamsSignInFirst
        }
        guard isCalendarConnected else {
            return text.teamsCalendarRequired
        }
        guard isPresenceEnabled else {
            return text.teamsBusyOffSubtitle
        }
        return text.localizedTeamsPresenceStatus(presenceStatusText)
    }
}

struct MicrosoftTeamsCallProtectionSettingsCard: View {
    let language: AppLanguage
    @Binding var isEnabled: Bool
    let statusText: String
    private var text: AppText { AppText(language: language) }

    var body: some View {
        MicrosoftTeamsProtectionToggleRow(
            title: text.teamsCallConfirm,
            subtitle: text.localizedCallBlockStatus(statusText),
            symbol: "phone.badge.checkmark",
            isOn: $isEnabled,
            help: text.teamsCallBlockHelp
        )
    }
}

struct MicrosoftTeamsControlScrollBlockSettingsCard: View {
    let language: AppLanguage
    @Binding var isEnabled: Bool
    let statusText: String
    private var text: AppText { AppText(language: language) }

    var body: some View {
        MicrosoftTeamsProtectionToggleRow(
            title: text.teamsControlScrollBlock,
            subtitle: isEnabled
                ? text.s(
                    "On in Teams",
                    "Teams에서 켜짐"
                )
                : text.localizedCallBlockStatus(statusText),
            symbol: "magnifyingglass.circle",
            isOn: $isEnabled,
            help: text.s("Blocks Control-scroll only inside the active Teams window.", "Teams 창이 활성화된 동안 그 창 안의 Control+스크롤만 차단합니다.")
        )
    }
}

private struct MicrosoftTeamsProtectionToggleRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    @Binding var isOn: Bool
    let help: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .help(help)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .menuSurface()
    }
}
