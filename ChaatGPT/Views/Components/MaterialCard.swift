import SwiftUI

// MARK: - Material Card Container

struct MaterialCard<Content: View>: View {
    let content: Content
    var padding: CGFloat     = MaterialTheme.Spacing.md
    var cornerRadius: CGFloat = MaterialTheme.Radius.md
    var shadowStyle: MaterialTheme.ShadowStyle = .medium

    init(padding: CGFloat = MaterialTheme.Spacing.md,
         cornerRadius: CGFloat = MaterialTheme.Radius.md,
         shadowStyle: MaterialTheme.ShadowStyle = .medium,
         @ViewBuilder content: () -> Content) {
        self.padding      = padding
        self.cornerRadius = cornerRadius
        self.shadowStyle  = shadowStyle
        self.content      = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(cornerRadius)
            .materialShadow(shadowStyle)
    }
}

// MARK: - Elevated Section Header

struct SectionHeader: View {
    let title: String
    var subtitle: String?
    var action: (() -> Void)?
    var actionLabel: String = "See all"

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(MaterialTheme.Typography.titleMedium)
                    .foregroundColor(MaterialTheme.Colors.textPrimary)
                if let sub = subtitle {
                    Text(sub)
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.textSecondary)
                }
            }
            Spacer()
            if let act = action {
                Button(action: act) {
                    Text(actionLabel)
                        .font(MaterialTheme.Typography.labelMedium)
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
            }
        }
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let icon: String
    let label: String
    var iconColor: Color = MaterialTheme.Colors.primary

    var body: some View {
        HStack(spacing: MaterialTheme.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(iconColor)
            Text(label)
                .font(MaterialTheme.Typography.bodySmall)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
        }
    }
}

// MARK: - Stat Badge

struct StatBadge: View {
    let value: String
    let label: String
    var color: Color = MaterialTheme.Colors.primary

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(MaterialTheme.Typography.titleSmall)
                .foregroundColor(color)
            Text(label)
                .font(MaterialTheme.Typography.labelSmall)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
        }
        .frame(minWidth: 60)
        .padding(.vertical, MaterialTheme.Spacing.sm)
        .padding(.horizontal, MaterialTheme.Spacing.sm)
        .background(color.opacity(0.08))
        .cornerRadius(MaterialTheme.Radius.sm)
    }
}
