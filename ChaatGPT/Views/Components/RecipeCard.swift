import SwiftUI

// MARK: - Large Recipe Card (for featured / horizontal scroll)

struct LargeRecipeCard: View {
    let recipe: Recipe
    var onAddToList: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header illustration
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    colors: [recipe.category.color, recipe.category.color.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 140)

                // Decorative pattern
                HStack {
                    Spacer()
                    Text(recipe.isVegetarian ? "🌿" : "🍗")
                        .font(.system(size: 72))
                        .opacity(0.25)
                        .padding(.trailing, 16)
                        .padding(.bottom, 8)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        TagChip(title: recipe.category.rawValue, color: .white)
                            .background(.clear)
                        Spacer()
                        if recipe.isVegetarian {
                            Image(systemName: "leaf.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                        }
                    }
                    Text(recipe.region.rawValue)
                        .font(MaterialTheme.Typography.labelSmall)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(MaterialTheme.Spacing.sm + 4)
            }

            // Content
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                Text(recipe.name)
                    .font(MaterialTheme.Typography.titleMedium)
                    .foregroundColor(MaterialTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(recipe.description)
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
                    .lineLimit(2)

                HStack(spacing: MaterialTheme.Spacing.md) {
                    InfoRow(icon: "clock", label: recipe.timeString)
                    InfoRow(icon: "person.2",
                            label: "\(recipe.servings) servings")
                    Spacer()
                    DifficultyBadge(difficulty: recipe.difficulty)
                }
            }
            .padding(MaterialTheme.Spacing.md)
        }
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.lg)
        .materialShadow(.medium)
        .frame(width: 280)
    }
}

// MARK: - Compact Recipe Row (for list view)

struct RecipeRow: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: MaterialTheme.Spacing.md) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: MaterialTheme.Radius.md)
                    .fill(recipe.category.color.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: recipe.category.icon)
                    .font(.system(size: 22))
                    .foregroundColor(recipe.category.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recipe.name)
                        .font(MaterialTheme.Typography.titleSmall)
                        .foregroundColor(MaterialTheme.Colors.textPrimary)
                    if recipe.isVegetarian {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 11))
                            .foregroundColor(MaterialTheme.Colors.secondary)
                    }
                }

                HStack(spacing: MaterialTheme.Spacing.sm) {
                    InfoRow(icon: "clock", label: recipe.timeString)
                    Text("•")
                        .foregroundColor(MaterialTheme.Colors.textHint)
                    Text(recipe.spiceEmoji)
                        .font(.system(size: 11))
                }
            }

            Spacer()

            DifficultyBadge(difficulty: recipe.difficulty)
        }
        .padding(MaterialTheme.Spacing.sm)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.low)
    }
}

// MARK: - Difficulty Badge

struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Text(difficulty.rawValue)
            .font(MaterialTheme.Typography.labelSmall)
            .foregroundColor(difficulty.color)
            .padding(.horizontal, MaterialTheme.Spacing.sm)
            .padding(.vertical, MaterialTheme.Spacing.xxs + 2)
            .background(difficulty.color.opacity(0.12))
            .clipShape(Capsule())
    }
}
