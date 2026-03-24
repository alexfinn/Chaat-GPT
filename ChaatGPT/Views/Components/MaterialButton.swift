import SwiftUI

// MARK: - Primary Button

struct PrimaryButton: View {
    let title: String
    var icon: String?
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: MaterialTheme.Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.85)
                } else if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(isLoading ? "Working..." : title)
                    .font(MaterialTheme.Typography.labelLarge)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, MaterialTheme.Spacing.md)
            .background(
                LinearGradient(
                    colors: [MaterialTheme.Colors.primary, MaterialTheme.Colors.primaryVariant],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(MaterialTheme.Radius.md)
            .materialShadow(.medium)
        }
        .disabled(isLoading)
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Secondary Button

struct SecondaryButton: View {
    let title: String
    var icon: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: MaterialTheme.Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(MaterialTheme.Typography.labelLarge)
            }
            .foregroundColor(MaterialTheme.Colors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, MaterialTheme.Spacing.md)
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(MaterialTheme.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: MaterialTheme.Radius.md)
                    .stroke(MaterialTheme.Colors.primary, lineWidth: 1.5)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - FAB (Floating Action Button)

struct FAB: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(
                    LinearGradient(
                        colors: [MaterialTheme.Colors.primary, MaterialTheme.Colors.primaryVariant],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .materialShadow(.elevated)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Icon Button

struct IconButton: View {
    let icon: String
    var color: Color = MaterialTheme.Colors.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .clipShape(Circle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Scale Button Style (press feedback)

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}
