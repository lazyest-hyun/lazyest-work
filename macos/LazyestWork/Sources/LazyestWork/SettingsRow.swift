import SwiftUI

enum SettingsRowMetrics {
    static let height: CGFloat = 60
    static let horizontalInset: CGFloat = 10
    static let iconSize: CGFloat = 22
    static let spacing: CGFloat = 10
    static let controlWidth: CGFloat = 128
    static let controlHeight: CGFloat = 28
}

/// Keeps settings aligned as account, permission, and loading states change.
struct SettingsRow<Icon: View, Control: View>: View {
    let title: String
    let subtitle: String
    let id: String
    private let icon: Icon
    private let control: Control

    init(
        title: String,
        subtitle: String = "",
        id: String,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder control: () -> Control
    ) {
        self.title = title
        self.subtitle = subtitle
        self.id = id
        self.icon = icon()
        self.control = control()
    }

    var body: some View {
        HStack(spacing: SettingsRowMetrics.spacing) {
            icon
                .frame(width: SettingsRowMetrics.iconSize, height: SettingsRowMetrics.iconSize)
                .workLayoutProbe("row.\(id).icon")

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                    .help(title)
                    .workLayoutProbe("row.\(id).title")

                Text(subtitle.isEmpty ? " " : subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(height: 14, alignment: .leading)
                    .help(subtitle)
                    .accessibilityHidden(subtitle.isEmpty)
                    .workLayoutProbe("row.\(id).subtitle")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            control
                .lineLimit(1)
                .controlSize(.small)
                .frame(
                    width: SettingsRowMetrics.controlWidth,
                    height: SettingsRowMetrics.controlHeight,
                    alignment: .trailing
                )
                .workLayoutProbe("row.\(id).control")
        }
        .padding(.horizontal, SettingsRowMetrics.horizontalInset)
        .frame(height: SettingsRowMetrics.height)
        .menuSurface()
        .workLayoutProbe("row.\(id)")
    }
}

struct SettingsRowSymbol: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.accentColor)
            .accessibilityHidden(true)
    }
}

extension SettingsRow where Icon == SettingsRowSymbol {
    init(
        title: String,
        subtitle: String = "",
        systemImage: String,
        @ViewBuilder control: () -> Control
    ) {
        self.init(
            title: title,
            subtitle: subtitle,
            id: systemImage,
            icon: { SettingsRowSymbol(systemImage: systemImage) },
            control: control
        )
    }
}
