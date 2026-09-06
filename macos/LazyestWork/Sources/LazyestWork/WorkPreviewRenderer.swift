#if LAZYEST_WORK_PREVIEW
import AppKit
import GoogleSignIn
import ObjectiveC
import SwiftUI

/// Compile-only documentation renderer. The normal application delegate, its
/// account stores, event taps, timers and network clients are never started.
@MainActor
enum WorkPreviewRenderer {
    static func run() throws {
        // Inspect the pinned SDK selector without instantiating a sign-in
        // client or touching Keychain. The release adapter relies on it.
        guard class_getInstanceMethod(GIDSignIn.self, NSSelectorFromString("initWithKeychainStore:authStateMigrationService:")) != nil else {
            throw NSError(domain: "LazyestWorkGoogleSDKContract", code: 1)
        }
        let output = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "/tmp/lazyest-work-previews", isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        for scheme in [ColorScheme.light, .dark] {
            NSApp.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
            let suffix = scheme == .dark ? "-dark" : ""
            try save(home, scheme: scheme, to: output.appendingPathComponent("work-overview\(suffix).png"))
            try save(teams, scheme: scheme, to: output.appendingPathComponent("work-teams\(suffix).png"))
        }
    }

    private static var home: some View {
        VStack(spacing: 0) {
            HeaderView(connectionState: .signedOut, language: .korean, isBusy: false, onRefresh: {}, onOpenSettings: {})
            MenuDivider()
            VStack(spacing: 16) {
                WorkspaceGrid(
                    apps: Array(WorkspaceApp.defaultApps.prefix(8)), language: .korean,
                    gmailUnreadCount: nil, isExpanded: true,
                    onToggleExpanded: {}, onManageApps: {}, onOpenURL: { _ in }
                )
                PrimaryCalendarCard(connectionState: .signedOut, language: .korean, isBusy: false, includesGmail: true, onSignIn: {})
            }
            .padding(16)
        }
    }

    private static var teams: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 24, height: 24)
                Text("Teams")
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            MenuDivider()
            VStack(spacing: 8) {
                MicrosoftTeamsCallProtectionSettingsCard(language: .korean, isEnabled: .constant(false), statusText: "Teams call block is off.")
                MicrosoftTeamsControlScrollBlockSettingsCard(language: .korean, isEnabled: .constant(false), statusText: "Teams call block is off.")
                MicrosoftTeamsSettingsCard(
                    language: .korean, connectionState: .signedOut, isCalendarConnected: false,
                    usesNativeAuth: true, isCLIInstalled: false, operation: .idle,
                    presenceStatusText: "", isPresenceEnabled: .constant(false),
                    onInstallCLI: {}, onConnect: {}, onResetSetup: {}, onSignOut: {}
                )
            }
            .padding(12)
        }
    }

    private static func save<V: View>(_ view: V, scheme: ColorScheme, to url: URL) throws {
        let content = view
            .frame(width: 420)
            .background(Color(nsColor: .windowBackgroundColor))
            .tint(MenuAppearance.accent)
            .accentColor(MenuAppearance.accent)
            .environment(\.colorScheme, scheme)
        let hostingView = NSHostingView(rootView: content)
        let fitting = hostingView.fittingSize
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: fitting), styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = hostingView
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        hostingView.frame = NSRect(origin: .zero, size: fitting)
        hostingView.layoutSubtreeIfNeeded()
        guard let bitmap = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds) else {
            throw NSError(domain: "LazyestWorkPreview", code: 1)
        }
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "LazyestWorkPreview", code: 2)
        }
        try data.write(to: url, options: .atomic)
        print(url.path)
    }
}
#endif
