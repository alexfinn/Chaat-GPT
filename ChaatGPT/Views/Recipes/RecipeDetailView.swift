import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @EnvironmentObject var shoppingVM: ShoppingListViewModel
    @State private var activeTab: DetailTab = .ingredients
    @State private var showAddedToast = false
    @Environment(\.dismiss) private var dismiss

    enum DetailTab: String, CaseIterable {
        case ingredients = "Ingredients"
        case method      = "Method"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero
                heroSection

                // Stats bar
                statsBar

                // Tab selector
                tabSelector
                    .padding(.top, MaterialTheme.Spacing.md)

                // Tab content
                tabContent
                    .padding(.horizontal, MaterialTheme.Spacing.md)
                    .padding(.top, MaterialTheme.Spacing.md)

                // Add to shopping list CTA
                addToListCTA
                    .padding(MaterialTheme.Spacing.md)
            }
        }
        .background(MaterialTheme.Colors.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            if showAddedToast {
                toastBanner
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 16)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showAddedToast)
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Background gradient
            LinearGradient(
                colors: [recipe.category.color, recipe.category.color.opacity(0.5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 220)

            // Decorative emoji
            HStack {
                Spacer()
                Text(recipe.isVegetarian ? "🌿" : "🍗")
                    .font(.system(size: 120))
                    .opacity(0.2)
                    .padding(.trailing, 8)
            }

            // Info overlay
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                // Badges row
                HStack(spacing: MaterialTheme.Spacing.sm) {
                    TagChip(title: recipe.category.rawValue, color: .white)
                    TagChip(title: recipe.region.rawValue, color: .white)
                    if recipe.isVegetarian {
                        TagChip(title: "Vegetarian", color: MaterialTheme.Colors.secondaryLight)
                    }
                }

                Text(recipe.name)
                    .font(MaterialTheme.Typography.headlineMedium)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 2)

                Text(recipe.description)
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(3)
            }
            .padding(MaterialTheme.Spacing.md)
        }
    }

    // MARK: - Stats

    private var statsBar: some View {
        HStack {
            Spacer()
            StatBadge(value: "\(recipe.prepTime)m",  label: "Prep",      color: MaterialTheme.Colors.secondary)
            Spacer()
            StatBadge(value: "\(recipe.cookTime)m",  label: "Cook",      color: MaterialTheme.Colors.primary)
            Spacer()
            StatBadge(value: recipe.timeString,      label: "Total",     color: MaterialTheme.Colors.accentDark)
            Spacer()
            StatBadge(value: "\(recipe.servings)",   label: "Servings",  color: MaterialTheme.Colors.textSecondary)
            Spacer()
            VStack(spacing: 2) {
                Text(recipe.spiceEmoji)
                    .font(.system(size: 14))
                Text("Spice")
                    .font(MaterialTheme.Typography.labelSmall)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
            }
            .frame(minWidth: 60)
            .padding(.vertical, MaterialTheme.Spacing.sm)
            Spacer()
        }
        .padding(.vertical, MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .materialShadow(.low)
    }

    // MARK: - Tab Selector

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(DetailTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { activeTab = tab }
                } label: {
                    VStack(spacing: 4) {
                        Text(tab.rawValue)
                            .font(MaterialTheme.Typography.titleSmall)
                            .foregroundColor(activeTab == tab
                                             ? MaterialTheme.Colors.primary
                                             : MaterialTheme.Colors.textSecondary)
                            .padding(.vertical, MaterialTheme.Spacing.sm)

                        Rectangle()
                            .fill(activeTab == tab ? MaterialTheme.Colors.primary : Color.clear)
                            .frame(height: 3)
                            .cornerRadius(1.5)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .background(MaterialTheme.Colors.surface)
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {
        switch activeTab {
        case .ingredients:
            ingredientsTab
        case .method:
            methodTab
        }
    }

    private var ingredientsTab: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            Text("For \(recipe.servings) servings")
                .font(MaterialTheme.Typography.labelMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
                .padding(.bottom, MaterialTheme.Spacing.xs)

            ForEach(recipe.ingredients) { ingredient in
                IngredientRow(ingredient: ingredient)
            }
        }
    }

    private var methodTab: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.md) {
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                StepCard(number: index + 1, text: step)
            }

            // Tags
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                Text("Tags")
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
                    .padding(.top, MaterialTheme.Spacing.md)
                FlowLayout(spacing: MaterialTheme.Spacing.xs) {
                    ForEach(recipe.tags, id: \.self) { tag in
                        TagChip(title: "#\(tag)")
                    }
                }
            }
        }
    }

    // MARK: - Add to List CTA

    private var addToListCTA: some View {
        let alreadyAdded = shoppingVM.items.contains { $0.recipeId == recipe.id }

        return VStack(spacing: MaterialTheme.Spacing.sm) {
            Divider()

            if alreadyAdded {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(MaterialTheme.Colors.success)
                    Text("Ingredients added to your shopping list")
                        .font(MaterialTheme.Typography.bodyMedium)
                        .foregroundColor(MaterialTheme.Colors.success)
                    Spacer()
                    Button("Remove") {
                        shoppingVM.removeRecipe(recipe.id)
                    }
                    .font(MaterialTheme.Typography.labelSmall)
                    .foregroundColor(MaterialTheme.Colors.error)
                }
                .padding(MaterialTheme.Spacing.md)
                .background(MaterialTheme.Colors.success.opacity(0.08))
                .cornerRadius(MaterialTheme.Radius.md)
            } else {
                PrimaryButton(title: "Add to Shopping List",
                              icon: "cart.badge.plus") {
                    shoppingVM.addFromRecipe(recipe)
                    triggerToast()
                }
            }
        }
    }

    private var toastBanner: some View {
        HStack(spacing: MaterialTheme.Spacing.sm) {
            Image(systemName: "cart.badge.checkmark")
                .foregroundColor(.white)
            Text("Ingredients added to your list!")
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(.white)
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.success)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.medium)
        .padding(.horizontal, MaterialTheme.Spacing.md)
    }

    private func triggerToast() {
        showAddedToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            showAddedToast = false
        }
    }
}

// MARK: - Ingredient Row

struct IngredientRow: View {
    let ingredient: RecipeIngredient

    var body: some View {
        HStack {
            Circle()
                .fill(MaterialTheme.Colors.primary.opacity(0.6))
                .frame(width: 6, height: 6)
            Text(ingredient.name)
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
            if ingredient.isOptional {
                Text("(optional)")
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(MaterialTheme.Colors.textHint)
            }
            Spacer()
            Text(ingredient.amount)
                .font(MaterialTheme.Typography.bodyMedium)
                .fontWeight(.medium)
                .foregroundColor(MaterialTheme.Colors.primary)
        }
        .padding(.vertical, MaterialTheme.Spacing.sm)
        Divider()
    }
}

// MARK: - Step Card

struct StepCard: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: MaterialTheme.Spacing.md) {
            // Step number
            ZStack {
                Circle()
                    .fill(MaterialTheme.Colors.primary)
                    .frame(width: 32, height: 32)
                Text("\(number)")
                    .font(MaterialTheme.Typography.labelLarge)
                    .foregroundColor(.white)
            }
            .padding(.top, 2)

            Text(text)
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.low)
    }
}
