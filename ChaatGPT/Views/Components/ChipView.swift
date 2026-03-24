import SwiftUI

// MARK: - Ingredient Chip

struct IngredientChip: View {
    let title: String
    let onRemove: (() -> Void)?

    init(_ title: String, onRemove: (() -> Void)? = nil) {
        self.title    = title
        self.onRemove = onRemove
    }

    var body: some View {
        HStack(spacing: MaterialTheme.Spacing.xs) {
            Text(title)
                .font(MaterialTheme.Typography.labelLarge)
                .foregroundColor(MaterialTheme.Colors.primary)

            if let remove = onRemove {
                Button(action: remove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(MaterialTheme.Colors.primary.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, MaterialTheme.Spacing.sm + 2)
        .padding(.vertical, MaterialTheme.Spacing.xs + 2)
        .background(MaterialTheme.Colors.chipBg)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(MaterialTheme.Colors.chipBorder, lineWidth: 1))
    }
}

// MARK: - Suggestion Chip (tap to add)

struct SuggestionChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if !isSelected {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                }
                Text(title)
                    .font(MaterialTheme.Typography.labelMedium)
            }
            .foregroundColor(isSelected ? .white : MaterialTheme.Colors.primary)
            .padding(.horizontal, MaterialTheme.Spacing.sm + 2)
            .padding(.vertical, MaterialTheme.Spacing.xs + 2)
            .background(isSelected ? MaterialTheme.Colors.primary : Color.clear)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(MaterialTheme.Colors.primary, lineWidth: 1.5))
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                }
                Text(title)
                    .font(MaterialTheme.Typography.labelMedium)
            }
            .foregroundColor(isSelected ? .white : MaterialTheme.Colors.textPrimary)
            .padding(.horizontal, MaterialTheme.Spacing.sm + 4)
            .padding(.vertical, MaterialTheme.Spacing.xs + 2)
            .background(isSelected ? MaterialTheme.Colors.primary : MaterialTheme.Colors.surface)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isSelected ? Color.clear : MaterialTheme.Colors.divider, lineWidth: 1))
            .materialShadow(isSelected ? .low : .low)
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Tag Chip (non-interactive)

struct TagChip: View {
    let title: String
    var color: Color = MaterialTheme.Colors.secondary

    var body: some View {
        Text(title)
            .font(MaterialTheme.Typography.labelSmall)
            .foregroundColor(color)
            .padding(.horizontal, MaterialTheme.Spacing.sm)
            .padding(.vertical, MaterialTheme.Spacing.xxs + 1)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
}
