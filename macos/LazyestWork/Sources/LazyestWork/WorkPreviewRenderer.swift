#if LAZYEST_WORK_PREVIEW
import AppKit
import Darwin
import GoogleSignIn
import ObjectiveC
import SwiftUI

/// Renders the production settings and editor views with synthetic values.
/// AppModel, the application delegate, account stores and network clients are
/// never constructed. Every action is inert; this is not a live account test.
@MainActor
enum WorkPreviewRenderer {
    private enum Fixture: String, CaseIterable {
        case signedOut = "signed-out"
        case connected
        case busy
        case approvalPending = "approval-pending"
        case error

        var isConnected: Bool { self == .connected || self == .approvalPending }
        var isBusy: Bool { self == .busy }
        var google: ConnectionState {
            if isConnected { return .connected(name: "Demo account", email: "demo@example.com") }
            return isBusy ? .loading : .signedOut
        }
        var microsoft: MicrosoftConnectionState {
            if isConnected { return .connected(account: "demo@example.com") }
            return self == .error ? .failed : .signedOut
        }
        var iconState: WorkspaceIconInstallState {
            switch self {
            case .connected: return .installed(24)
            case .busy: return .installing
            case .error: return .failed
            default: return .idle
            }
        }
    }

    private struct Rect: Codable {
        let x: Double
        let y: Double
        let width: Double
        let height: Double
        init(_ rect: CGRect) {
            x = Double(rect.minX)
            y = Double(rect.minY)
            width = Double(rect.width)
            height = Double(rect.height)
        }
    }

    private struct Evidence: Codable {
        let image: String
        let kind: String
        let route: String
        let fixture: String
        let language: String
        let appearance: String
        let requestedSize: Rect
        let actualWindow: Rect
        let actualHostingView: Rect
        let frames: [String: Rect]
        let settledFrames: [String: Rect]
    }

    private struct Report: Encodable {
        let schemaVersion = 1
        let scope: String
        let excluded: [String]
        let criteria: [String]
        let screenshotCount: Int
        let assertionCount: Int
        let failures: [String]
        let screenshots: [Evidence]
    }

    private final class Observations {
        var frames: [String: CGRect] = [:]
    }

    private struct Capture {
        let evidence: Evidence
        let frames: [String: CGRect]
        let settledFrames: [String: CGRect]
    }

    private static var assertionCount = 0
    private static var failures: [String] = []
    private static let tolerance: CGFloat = 0.75
    private static let width: CGFloat = 420

    static func run() throws {
        // Validate the pinned SDK selector without instantiating its client or
        // inspecting Keychain. The distribution adapter uses this selector.
        guard class_getInstanceMethod(GIDSignIn.self, NSSelectorFromString("initWithKeychainStore:authStateMigrationService:")) != nil else {
            throw NSError(domain: "LazyestWorkGoogleSDKContract", code: 1)
        }
        let output = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "/tmp/lazyest-work-previews", isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        assertionCount = 0
        failures = []
        if CommandLine.arguments.contains("--probe-teams") {
            _ = try save(settingsView(section: .teams, fixture: .signedOut, language: .korean, scheme: .light), kind: "production-settings-page", route: "teams", fixture: "signed-out", language: .korean, scheme: .light, height: 590, output: output)
            finishProbe()
            return
        }
        if CommandLine.arguments.contains("--probe-confirmation") {
            var panels: [Evidence] = []
            for language in AppLanguage.allCases {
                for scheme in [ColorScheme.light, .dark] {
                    NSApp.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
                    panels.append(try saveConfirmation(language: language, scheme: scheme, output: output))
                }
            }
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(panels).write(to: output.appendingPathComponent("confirmation-probe.json"), options: .atomic)
            finishProbe()
            return
        }
        var evidence: [Evidence] = []
        var settings: [Capture] = []
        var editors: [Capture] = []
        for language in AppLanguage.allCases {
            for scheme in [ColorScheme.light, .dark] {
                NSApp.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
                for height in [CGFloat(420), CGFloat(590)] {
                    for fixture in Fixture.allCases {
                        for section in AppSettingsSection.allCases {
                            let capture = try save(
                                settingsView(section: section, fixture: fixture, language: language, scheme: scheme),
                                kind: "production-settings-page", route: section.rawValue,
                                fixture: fixture.rawValue, language: language, scheme: scheme,
                                height: height, output: output
                            )
                            auditSettings(capture)
                            settings.append(capture)
                            evidence.append(capture.evidence)
                        }
                    }
                    for variant in ["built-in", "custom", "long-title"] {
                        let capture = try save(
                            WorkspaceAppsEditor(initialApps: editorApps(variant: variant), language: language, onDone: {}, onUpdateApps: { _ in }),
                            kind: "production-editor-page", route: "workspace-editor", fixture: variant,
                            language: language, scheme: scheme, height: height, output: output
                        )
                        auditEditor(capture)
                        editors.append(capture)
                        evidence.append(capture.evidence)
                    }
                }
                // The optional Microsoft CLI path uses the same production
                // card, with explicit availability instead of host detection.
                for operation in [MicrosoftTeamsOperation.idle, .installingCLI, .settingUp, .signingIn, .signingOut] {
                    let label = operationLabel(operation)
                    let capture = try save(
                        MicrosoftTeamsSettingsCard(
                            language: language, connectionState: .missingSetup, isCalendarConnected: false,
                            usesNativeAuth: false, isCLIInstalled: operation != .idle && operation != .installingCLI,
                            operation: operation, presenceStatusText: "", isPresenceEnabled: .constant(false),
                            onInstallCLI: {}, onConnect: {}, onResetSetup: {}, onSignOut: {}
                        ).padding(10).frame(maxHeight: .infinity, alignment: .top),
                        kind: "production-component", route: "teams-helper", fixture: label,
                        language: language, scheme: scheme, height: 420, output: output
                    )
                    auditRows(capture)
                    evidence.append(capture.evidence)
                }
                // Documentation overview is a composition of production home
                // components. It does not claim to exercise AppModel or live
                // popover navigation, which intentionally remain unstarted.
                let overview = try save(
                    overviewComponents(language: language), kind: "production-component-composition",
                    route: "overview", fixture: "signed-out", language: language, scheme: scheme,
                    height: 420, output: output
                )
                evidence.append(overview.evidence)
                evidence.append(try saveConfirmation(language: language, scheme: scheme, output: output))
                if language == .korean {
                    let suffix = scheme == .dark ? "-dark" : ""
                    try copyPreview(overview.evidence.image, to: "work-overview\(suffix).png", in: output)
                    if let teams = settings.first(where: { $0.evidence.route == "teams" && $0.evidence.fixture == "signed-out" && $0.evidence.language == "ko" && $0.evidence.appearance == appearanceName(scheme) && $0.evidence.requestedSize.height == 590 }) {
                        try copyPreview(teams.evidence.image, to: "work-teams\(suffix).png", in: output)
                    }
                }
            }
        }
        auditPeerPages(settings)
        auditEditorVariants(editors)
        let report = Report(
            scope: "Actual AppSettingsView (all four sections) and WorkspaceAppsEditor, Korean/English, light/dark, 420x420 and 420x590. Synthetic account, busy, approval and error values. Actual Teams confirmation panel construction without opening it. Additional production Teams helper and home component renders.",
            excluded: ["Real account sign-in, calendar notifications, Teams messages, external URLs, downloads, system permission prompts, drag and drop, and AppModel-driven live popover resizing are not executed.", "Offscreen render evidence does not prove live service availability or physical-device behavior."],
            criteria: ["Actual window and hosting sizes equal the requested viewport.", "Peer settings sections begin at the same header, selector and first-row coordinates.", "Every settings row shares the same icon and title columns, fixed row height and title offset.", "Controls do not overlap their title or leave the card.", "Stable fixture layout remains unchanged after another layout pass.", "Editor header, detail card and grid begin at the same coordinates when switching between built-in, custom and long-title apps."],
            screenshotCount: evidence.count, assertionCount: assertionCount,
            failures: failures, screenshots: evidence
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(report).write(to: output.appendingPathComponent("work-ui-layout-audit.json"), options: .atomic)
        print("Work UI audit: \(evidence.count) renders, \(assertionCount) assertions, \(failures.count) failures")
        for failure in failures.prefix(30) { print("FAIL: \(failure)") }
        if !failures.isEmpty {
            fflush(stdout)
            exit(EXIT_FAILURE)
        }
    }

    private static func finishProbe() {
        print("Work UI probe: \(assertionCount) assertions, \(failures.count) failures")
        for failure in failures { print("FAIL: \(failure)") }
        if !failures.isEmpty { fflush(stdout); exit(EXIT_FAILURE) }
    }

    private static func settingsView(section: AppSettingsSection, fixture: Fixture, language: AppLanguage, scheme: ColorScheme) -> some View {
        let appearance: AppAppearance = scheme == .dark ? .dark : .light
        let text = AppText(language: language)
        let enabled = fixture.isConnected
        return AppSettingsView(
            connectionState: fixture.google, isBusy: fixture.isBusy,
            errorMessage: fixture == .error ? text.s("Connection could not be verified. Sign in again to continue.", "연결을 확인할 수 없습니다. 다시 로그인해 주세요.") : nil,
            errorRecovery: fixture == .error ? .googleConnection : nil,
            gmailErrorMessage: nil, gmailErrorRecovery: nil,
            initialAlertLeadMinutes: 5,
            initialCalendarNotificationsEnabled: enabled, currentCalendarNotificationsEnabled: enabled,
            initialLanguage: language, currentLanguage: language,
            initialAppearance: appearance, currentAppearance: appearance,
            initialMeetingFocusEnabled: enabled && fixture != .approvalPending, currentMeetingFocusEnabled: enabled && fixture != .approvalPending,
            meetingFocusApprovalPending: fixture == .approvalPending,
            meetingFocusStatusText: enabled ? text.s("Watching accepted meetings.", "수락한 회의를 확인합니다.") : text.s("Meeting Focus is off.", "회의 집중 모드가 꺼져 있습니다."),
            initialTeamsPresenceEnabled: enabled, currentTeamsPresenceEnabled: enabled,
            initialTeamsCallBlockEnabled: enabled && fixture != .approvalPending, currentTeamsCallBlockEnabled: enabled && fixture != .approvalPending,
            initialTeamsControlScrollBlockEnabled: enabled && fixture != .approvalPending, currentTeamsControlScrollBlockEnabled: enabled && fixture != .approvalPending,
            teamsCallBlockPermissionPending: fixture == .approvalPending,
            teamsCallBlockStatusText: fixture == .approvalPending ? "Waiting for Accessibility permission. Enable Lazyest Work in System Settings." : enabled ? "On. Teams calls require confirmation." : "Teams call block is off.",
            teamsPresenceStatusText: "Watching accepted calendar events. No active accepted event now.",
            microsoftConnectionState: fixture.microsoft,
            microsoftSetupConfig: MicrosoftSetupConfig(clientID: "00000000-0000-4000-8000-000000000001", tenantID: "organizations"),
            microsoftTeamsOperation: fixture.isBusy ? .signingIn : .idle,
            initialMailBadgeEnabled: enabled, currentMailBadgeEnabled: enabled,
            initialLaunchAtLoginEnabled: enabled, currentLaunchAtLoginEnabled: enabled,
            onDone: {}, onRecoverError: { _ in }, onSignIn: {}, onSignOut: {},
            onOpenNotificationSettings: {}, onOpenGitHub: {},
            onUpdateLanguage: { _ in }, onUpdateAppearance: { _ in }, onUpdateAlertLeadMinutes: { _ in },
            onUpdateCalendarNotifications: { _ in }, onSendTestCalendarNotification: {},
            onUpdateMeetingFocus: { _ in false }, onApproveMeetingFocus: {},
            onInstallMicrosoftCLI: {}, onConnectMicrosoftTeams: {}, onResetMicrosoftTeamsSetup: {}, onSignOutMicrosoftTeams: {},
            onUpdateTeamsPresence: { _ in false }, onUpdateTeamsCallBlock: { _ in false }, onUpdateTeamsControlScrollBlock: { _ in false },
            onRefreshTeamsCallBlockPermissions: {}, onUpdateMailBadge: { _ in }, onUpdateLaunchAtLogin: { _ in },
            initialSection: section, initialIconInstallState: fixture.iconState
        )
    }

    private static func editorApps(variant: String) -> [WorkspaceApp] {
        guard variant != "built-in" else { return WorkspaceApp.defaultApps }
        let custom = WorkspaceApp(
            id: "preview-custom", title: variant == "long-title" ? "Example project workspace with a deliberately long display name" : "Example project",
            urlString: "https://example.com/workspace", iconName: "", symbolName: "globe",
            isEnabled: true, isBuiltIn: false
        )
        return [custom] + WorkspaceApp.defaultApps
    }

    private static func overviewComponents(language: AppLanguage) -> some View {
        VStack(spacing: 0) {
            HeaderView(connectionState: .signedOut, language: language, isBusy: false, onRefresh: {}, onOpenSettings: {})
            MenuDivider()
            VStack(spacing: 16) {
                WorkspaceGrid(
                    apps: Array(WorkspaceApp.defaultApps.prefix(8)), language: language,
                    gmailUnreadCount: nil, isExpanded: true,
                    onToggleExpanded: {}, onManageApps: {}, onOpenURL: { _ in }
                )
                PrimaryCalendarCard(connectionState: .signedOut, language: language, isBusy: false, includesGmail: true, onSignIn: {})
            }
            .padding(16)
            Spacer(minLength: 0)
        }
    }

    private static func save<V: View>(_ view: V, kind: String, route: String, fixture: String, language: AppLanguage, scheme: ColorScheme, height: CGFloat, output: URL) throws -> Capture {
        let size = NSSize(width: width, height: height)
        let observations = Observations()
        let name = "\(route)-\(fixture)-\(language.rawValue)-\(appearanceName(scheme))-\(Int(height)).png"
        let content = view
            .frame(width: size.width, height: size.height, alignment: .top)
            .background(Color(nsColor: .windowBackgroundColor))
            .tint(MenuAppearance.accent)
            .accentColor(MenuAppearance.accent)
            .environment(\.colorScheme, scheme)
            .coordinateSpace(name: WorkUILayoutFramesKey.coordinateSpace)
            .onPreferenceChange(WorkUILayoutFramesKey.self) { observations.frames = $0 }
        let hostingView = NSHostingView(rootView: content)
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hostingView
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        hostingView.frame = NSRect(origin: .zero, size: size)
        window.setContentSize(size)
        settle(hostingView)
        let frames = observations.frames
        window.displayIfNeeded()
        settle(hostingView)
        let settledFrames = observations.frames
        check(close(window.contentRect(forFrameRect: window.frame).size.width, size.width) && close(window.contentRect(forFrameRect: window.frame).size.height, size.height), "\(name): OS window matches requested viewport")
        check(close(hostingView.bounds.width, size.width) && close(hostingView.bounds.height, size.height), "\(name): hosting view matches requested viewport")
        check(equalFrames(frames, settledFrames), "\(name): no geometry drift on repeated layout")
        hostingView.needsDisplay = true
        hostingView.display()
        guard let bitmap = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds) else {
            throw NSError(domain: "LazyestWorkPreview", code: 1)
        }
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)
        if route == "teams", let control = settledFrames["row.phone.badge.checkmark.control"] {
            check(hasVisibleNativeSwitch(in: bitmap, control: control, viewSize: size), "\(name): first Teams switch is visibly rendered")
        }
        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "LazyestWorkPreview", code: 2)
        }
        try data.write(to: output.appendingPathComponent(name), options: .atomic)
        let evidence = Evidence(
            image: name, kind: kind, route: route, fixture: fixture,
            language: language.rawValue, appearance: appearanceName(scheme),
            requestedSize: Rect(NSRect(origin: .zero, size: size)),
            actualWindow: Rect(window.contentRect(forFrameRect: window.frame)),
            actualHostingView: Rect(hostingView.bounds),
            frames: frames.mapValues(Rect.init), settledFrames: settledFrames.mapValues(Rect.init)
        )
        window.contentView = nil
        window.close()
        return Capture(evidence: evidence, frames: frames, settledFrames: settledFrames)
    }

    private static func saveConfirmation(language: AppLanguage, scheme: ColorScheme, output: URL) throws -> Evidence {
        let controller = TeamsCallConfirmationController(language: language)
        let panel = controller.previewPanel
        guard let view = panel.contentView else { throw NSError(domain: "LazyestWorkConfirmationPreview", code: 1) }
        // This is the production panel, including its full-size titlebar
        // content. It is never ordered on screen or run modally.
        let requestedSize = panel.frame.size
        panel.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        let name = "teams-confirmation-\(language.rawValue)-\(appearanceName(scheme)).png"
        settle(view)
        let frames = topOriginFrames(controller.previewLayoutFrames, in: view)
        panel.displayIfNeeded()
        settle(view)
        let settled = topOriginFrames(controller.previewLayoutFrames, in: view)
        check(close(view.bounds.width, requestedSize.width) && close(view.bounds.height, requestedSize.height), "\(name): full-size panel content matches its configured viewport")
        check(!view.hasAmbiguousLayout, "\(name): confirmation content has unambiguous constraints")
        check(equalFrames(frames, settled), "\(name): confirmation layout remains stable")
        for key in ["icon", "title", "message", "cancel", "confirm", "header", "buttons"] {
            check(frames["confirmation." + key] != nil, "\(name): \(key) is measurable")
        }
        if let icon = frames["confirmation.icon"], let title = frames["confirmation.title"], let message = frames["confirmation.message"], let cancel = frames["confirmation.cancel"], let confirm = frames["confirmation.confirm"] {
            check(close(icon.minX, 24) && close(icon.minY, 24) && close(icon.width, 34) && close(icon.height, 34), "\(name): confirmation icon uses its fixed slot")
            check(close(title.minX, 72) && close(title.minY, 24), "\(name): confirmation title uses the common origin")
            check(icon.maxX + 13 <= title.minX && title.maxX <= view.bounds.maxX - 23, "\(name): confirmation title clears icon and edge")
            check(title.maxY + 7 <= message.minY && message.maxY + 8 <= cancel.minY, "\(name): title, message and buttons do not overlap")
            check(close(cancel.width, 96) && close(confirm.width, 112) && close(cancel.minY, confirm.minY) && cancel.maxX + 9 <= confirm.minX, "\(name): action widths, baseline and spacing are stable")
            check(confirm.maxX <= view.bounds.maxX - 23, "\(name): confirmation action stays inside the panel")
        }
        view.needsDisplay = true
        view.display()
        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { throw NSError(domain: "LazyestWorkConfirmationPreview", code: 2) }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        // A non-opaque AppKit content view inherits its window background
        // at runtime. Include that same background in the offscreen artifact.
        let data = try opaquePanelPNG(bitmap, appearance: panel.effectiveAppearance)
        try data.write(to: output.appendingPathComponent(name), options: .atomic)
        let evidence = Evidence(image: name, kind: "production-panel", route: "teams-confirmation", fixture: "unopened", language: language.rawValue, appearance: appearanceName(scheme), requestedSize: Rect(CGRect(origin: .zero, size: requestedSize)), actualWindow: Rect(panel.frame), actualHostingView: Rect(view.bounds), frames: frames.mapValues(Rect.init), settledFrames: settled.mapValues(Rect.init))
        panel.close()
        return evidence
    }

    private static func opaquePanelPNG(_ source: NSBitmapImageRep, appearance: NSAppearance) throws -> Data {
        guard let image = source.cgImage, let context = CGContext(data: nil, width: source.pixelsWide, height: source.pixelsHigh, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw NSError(domain: "LazyestWorkConfirmationPreview", code: 3) }
        appearance.performAsCurrentDrawingAppearance {
            let bounds = CGRect(x: 0, y: 0, width: source.pixelsWide, height: source.pixelsHigh)
            context.setFillColor(NSColor.windowBackgroundColor.cgColor)
            context.fill(bounds)
            context.setBlendMode(.normal)
            context.draw(image, in: bounds)
        }
        guard let rendered = context.makeImage(), let data = NSBitmapImageRep(cgImage: rendered).representation(using: .png, properties: [:]) else { throw NSError(domain: "LazyestWorkConfirmationPreview", code: 4) }
        return data
    }

    private static func topOriginFrames(_ frames: [String: CGRect], in view: NSView) -> [String: CGRect] {
        guard !view.isFlipped else { return frames }
        return frames.mapValues { CGRect(x: $0.minX, y: view.bounds.height - $0.maxY, width: $0.width, height: $0.height) }
    }

    private static func settle(_ view: NSView) {
        view.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.025))
        view.layoutSubtreeIfNeeded()
    }

    private static func hasVisibleNativeSwitch(in bitmap: NSBitmapImageRep, control: CGRect, viewSize: CGSize) -> Bool {
        // The measured control slot alone cannot prove an AppKit-backed switch
        // was painted. Sample its rightmost 48x24 points for the knob/track
        // contrast; the initial cache-only capture sometimes omitted it.
        let scaleX = CGFloat(bitmap.pixelsWide) / viewSize.width
        let scaleY = CGFloat(bitmap.pixelsHigh) / viewSize.height
        let rect = CGRect(x: control.maxX - 48, y: control.midY - 12, width: 48, height: 24)
        var minimum: CGFloat = 1
        var maximum: CGFloat = 0
        for y in stride(from: max(0, Int(rect.minY * scaleY)), to: min(bitmap.pixelsHigh, Int(rect.maxY * scaleY)), by: 2) {
            for x in stride(from: max(0, Int(rect.minX * scaleX)), to: min(bitmap.pixelsWide, Int(rect.maxX * scaleX)), by: 2) {
                guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                let brightness = (color.redComponent + color.greenComponent + color.blueComponent) / 3
                minimum = min(minimum, brightness)
                maximum = max(maximum, brightness)
            }
        }
        return maximum - minimum > 0.04
    }

    private static func auditSettings(_ capture: Capture) {
        for key in ["page.header", "page.title", "settings.selector", "settings.content"] {
            check(capture.frames[key] != nil, "\(capture.evidence.image): required probe \(key) exists")
        }
        let expectedCounts = ["general": 5, "notifications": 6, "teams": 4, "account": 2]
        check(rows(in: capture.frames).count == expectedCounts[capture.evidence.route], "\(capture.evidence.image): every expected settings row is measurable")
        auditRows(capture)
    }

    private static func auditRows(_ capture: Capture) {
        let rows = rows(in: capture.frames)
        for (key, row) in rows {
            check(close(row.height, 60), "\(capture.evidence.image): \(key) has the 60-point row height")
            check(close(row.minX, 10) && close(row.width, 400), "\(capture.evidence.image): \(key) uses the 10-point page inset")
            guard let icon = capture.frames[key + ".icon"], let title = capture.frames[key + ".title"] else {
                check(false, "\(capture.evidence.image): \(key) has icon and title probes")
                continue
            }
            check(close(icon.minX, 20) && close(icon.width, 22) && close(icon.height, 22) && close(icon.midY, row.midY), "\(capture.evidence.image): \(key) has the common icon slot")
            check(close(title.minX, 52), "\(capture.evidence.image): \(key) has the common text column")
            check(title.height > 0 && title.maxX <= row.maxX - 9, "\(capture.evidence.image): \(key) title is inside its card")
            check(icon.maxX <= title.minX - 9, "\(capture.evidence.image): \(key) icon does not overlap title")
            if let control = capture.frames[key + ".control"] {
                check(control.maxX <= row.maxX - 9 && control.minX >= title.maxX + 7, "\(capture.evidence.image): \(key) control has clear spacing and stays in its card")
            }
        }
        if let baseline = rows.first?.value {
            for (key, row) in rows {
                check(close(row.height, baseline.height), "\(capture.evidence.image): \(key) uses the same row height")
            }
        }
    }

    private static func auditPeerPages(_ captures: [Capture]) {
        guard let baseline = captures.first else { return }
        let baselineRows = rows(in: baseline.frames)
        let first = baselineRows.map(\.value).min(by: { $0.minY < $1.minY })
        let baselineTitleOffset = baselineRows.first.flatMap { key, row in baseline.frames[key + ".title"].map { $0.minY - row.minY } }
        for capture in captures {
            if let baselineTitleOffset {
                for (key, row) in rows(in: capture.frames) {
                    if let title = capture.frames[key + ".title"] {
                        check(close(title.minY - row.minY, baselineTitleOffset), "\(capture.evidence.image): \(key) title stays at the common vertical offset")
                    }
                }
            }
            for key in ["page.header", "page.title", "settings.selector"] {
                if let expected = baseline.frames[key], let actual = capture.frames[key] {
                    // Text width is language-dependent. Origin and reserved
                    // vertical space must stay fixed across peer navigation.
                    check(close(expected.minX, actual.minX) && close(expected.minY, actual.minY) && close(expected.height, actual.height), "\(capture.evidence.image): \(key) stays on the common navigation origin")
                }
            }
            if let first, let actual = rows(in: capture.frames).map(\.value).min(by: { $0.minY < $1.minY }) {
                check(close(first.minX, actual.minX) && close(first.minY, actual.minY), "\(capture.evidence.image): first setting row stays in the same position")
            }
        }
    }

    private static func auditEditor(_ capture: Capture) {
        for key in ["page.header", "page.title", "editor.detail", "editor.grid"] {
            check(capture.frames[key] != nil, "\(capture.evidence.image): required probe \(key) exists")
        }
    }

    private static func auditEditorVariants(_ captures: [Capture]) {
        guard let baseline = captures.first else { return }
        for capture in captures {
            for key in ["page.header", "page.title", "editor.detail", "editor.grid"] {
                if let expected = baseline.frames[key], let actual = capture.frames[key] {
                    check(close(expected.minX, actual.minX) && close(expected.minY, actual.minY), "\(capture.evidence.image): \(key) origin is stable across app selection")
                }
            }
        }
    }

    private static func rows(in frames: [String: CGRect]) -> [String: CGRect] {
        frames.filter { key, _ in
            key.hasPrefix("row.") && ![".icon", ".title", ".control", ".subtitle"].contains(where: key.hasSuffix)
        }
    }

    private static func equalFrames(_ lhs: [String: CGRect], _ rhs: [String: CGRect]) -> Bool {
        guard lhs.keys.sorted() == rhs.keys.sorted() else { return false }
        return lhs.allSatisfy { key, expected in
            guard let actual = rhs[key] else { return false }
            return close(expected.minX, actual.minX) && close(expected.minY, actual.minY) && close(expected.width, actual.width) && close(expected.height, actual.height)
        }
    }

    private static func close(_ lhs: CGFloat, _ rhs: CGFloat) -> Bool { abs(lhs - rhs) <= tolerance }
    private static func check(_ condition: Bool, _ label: String) {
        assertionCount += 1
        if !condition { failures.append(label) }
    }
    private static func appearanceName(_ scheme: ColorScheme) -> String { scheme == .dark ? "dark" : "light" }
    private static func operationLabel(_ operation: MicrosoftTeamsOperation) -> String {
        switch operation {
        case .idle: return "missing-helper"
        case .installingCLI: return "installing-helper"
        case .settingUp: return "setting-up"
        case .signingIn: return "signing-in"
        case .signingOut: return "signing-out"
        }
    }
    private static func copyPreview(_ source: String, to destination: String, in output: URL) throws {
        let destinationURL = output.appendingPathComponent(destination)
        if FileManager.default.fileExists(atPath: destinationURL.path) { try FileManager.default.removeItem(at: destinationURL) }
        try FileManager.default.copyItem(at: output.appendingPathComponent(source), to: destinationURL)
    }
}
#endif
