import SwiftUI

struct IngredientsView: View {
    @StateObject private var vm = IngredientsViewModel()
    @State private var showSettings = false
    @FocusState private var fieldFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MaterialTheme.Spacing.lg) {

                    // Header Banner
                    headerBanner

                    // Input Field
                    inputSection

                    // Quick-add suggestions
                    if vm.ingredients.count < 15 {
                        quickAddSection
                    }

                    // Current ingredient chips
                    if !vm.ingredients.isEmpty {
                        ingredientChipsSection
                    }

                    // Action button
                    if !vm.ingredients.isEmpty {
                        actionSection
                    }

                    // Results
                    if let result = vm.suggestionResult {
                        suggestionsSection(result)
                    }

                    // Empty state
                    if vm.ingredients.isEmpty && vm.suggestionResult == nil {
                        emptyState
                    }
                }
                .padding(.horizontal, MaterialTheme.Spacing.md)
                .padding(.bottom, MaterialTheme.Spacing.xxl)
            }
            .background(MaterialTheme.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Chaat GPT")
                        .font(MaterialTheme.Typography.titleLarge)
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gear")
                            .foregroundColor(MaterialTheme.Colors.primary)
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .alert("Error", isPresented: $vm.showError, actions: {
                Button("OK", role: .cancel) {}
                Button("Settings") { showSettings = true }
            }, message: {
                Text(vm.errorMessage ?? "An unknown error occurred.")
            })
        }
    }

    // MARK: - Subviews

    private var headerBanner: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: MaterialTheme.Radius.lg)
                .fill(
                    LinearGradient(
                        colors: [MaterialTheme.Colors.primary, MaterialTheme.Colors.primaryVariant],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(height: 130)

            // Decorative emoji
            HStack {
                Spacer()
                Text("🍛")
                    .font(.system(size: 80))
                    .opacity(0.3)
                    .padding(.trailing, 12)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("What's in your kitchen?")
                    .font(MaterialTheme.Typography.headlineSmall)
                    .foregroundColor(.white)
                Text("Add your ingredients and discover what you can cook.")
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(MaterialTheme.Spacing.md)
        }
        .materialShadow(.medium)
        .padding(.top, MaterialTheme.Spacing.sm)
    }

    private var inputSection: some View {
        HStack(spacing: MaterialTheme.Spacing.sm) {
            HStack {
                Image(systemName: "leaf")
                    .foregroundColor(MaterialTheme.Colors.textHint)
                    .font(.system(size: 16))
                TextField("e.g. Chicken, Onion, Cumin…", text: $vm.inputText)
                    .font(MaterialTheme.Typography.bodyLarge)
                    .focused($fieldFocused)
                    .onSubmit { vm.addFromInput() }
                if !vm.inputText.isEmpty {
                    Button { vm.inputText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(MaterialTheme.Colors.textHint)
                    }
                }
            }
            .padding(MaterialTheme.Spacing.md)
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(MaterialTheme.Radius.md)
            .materialShadow(.low)

            Button(action: vm.addFromInput) {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(MaterialTheme.Colors.primary)
                    .cornerRadius(MaterialTheme.Radius.md)
                    .materialShadow(.low)
            }
            .disabled(vm.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            Text("Common ingredients")
                .font(MaterialTheme.Typography.labelMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)

            FlowLayout(spacing: MaterialTheme.Spacing.xs) {
                ForEach(vm.suggestions, id: \.self) { suggestion in
                    SuggestionChip(
                        title: suggestion,
                        isSelected: vm.ingredients.contains(suggestion)
                    ) {
                        if vm.ingredients.contains(suggestion) {
                            vm.removeIngredient(suggestion)
                        } else {
                            vm.addIngredient(suggestion)
                        }
                    }
                }
            }
        }
    }

    private var ingredientChipsSection: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            HStack {
                Text("Your ingredients (\(vm.ingredients.count))")
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
                Spacer()
                Button("Clear all") { withAnimation { vm.clearAll() } }
                    .font(MaterialTheme.Typography.labelSmall)
                    .foregroundColor(MaterialTheme.Colors.error)
            }

            FlowLayout(spacing: MaterialTheme.Spacing.xs) {
                ForEach(vm.ingredients, id: \.self) { ing in
                    IngredientChip(ing) {
                        withAnimation { vm.removeIngredient(ing) }
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.low)
    }

    private var actionSection: some View {
        PrimaryButton(
            title: "Find Dishes I Can Make",
            icon: "sparkles",
            isLoading: vm.isLoading
        ) {
            fieldFocused = false
            Task { await vm.findDishes() }
        }
    }

    private func suggestionsSection(_ result: SuggestionResult) -> some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.md) {
            // Tip card
            HStack(alignment: .top, spacing: MaterialTheme.Spacing.sm) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(MaterialTheme.Colors.accent)
                Text(result.tip)
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(MaterialTheme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(MaterialTheme.Spacing.md)
            .background(MaterialTheme.Colors.accent.opacity(0.1))
            .cornerRadius(MaterialTheme.Radius.md)

            SectionHeader(title: "You Can Make \(result.dishes.count) Dishes",
                          subtitle: "Sorted by ingredient match")

            ForEach(result.dishes) { dish in
                DishSuggestionCard(dish: dish)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: result.dishes.count)
    }

    private var emptyState: some View {
        VStack(spacing: MaterialTheme.Spacing.md) {
            Text("🫙")
                .font(.system(size: 64))
            Text("Your pantry is empty")
                .font(MaterialTheme.Typography.titleMedium)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
            Text("Add ingredients above to discover what Indian dishes you can cook today.")
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, MaterialTheme.Spacing.xxl)
    }
}

// MARK: - Dish Suggestion Card

struct DishSuggestionCard: View {
    let dish: DishSuggestion
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            // Top row
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dish.name)
                        .font(MaterialTheme.Typography.titleSmall)
                        .foregroundColor(MaterialTheme.Colors.textPrimary)
                    Text(dish.description)
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.textSecondary)
                        .lineLimit(expanded ? nil : 2)
                }
                Spacer(minLength: 8)

                // Match ring
                MatchRing(percentage: dish.matchPercentage)
            }

            // Meta chips
            HStack(spacing: MaterialTheme.Spacing.sm) {
                TagChip(title: dish.difficulty, color: difficultyColor(dish.difficulty))
                TagChip(title: dish.cookTime,   color: MaterialTheme.Colors.secondary)
            }

            // Expand/collapse
            if !dish.missingIngredients.isEmpty || expanded {
                Button { withAnimation { expanded.toggle() } } label: {
                    HStack {
                        Text(expanded ? "Show less" : "What's missing?")
                            .font(MaterialTheme.Typography.labelSmall)
                            .foregroundColor(MaterialTheme.Colors.primary)
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10))
                            .foregroundColor(MaterialTheme.Colors.primary)
                    }
                }
            }

            if expanded {
                VStack(alignment: .leading, spacing: MaterialTheme.Spacing.xs) {
                    if !dish.availableIngredients.isEmpty {
                        Label("You have", systemImage: "checkmark.circle.fill")
                            .font(MaterialTheme.Typography.labelSmall)
                            .foregroundColor(MaterialTheme.Colors.success)
                        FlowLayout(spacing: MaterialTheme.Spacing.xs) {
                            ForEach(dish.availableIngredients, id: \.self) {
                                TagChip(title: $0, color: MaterialTheme.Colors.success)
                            }
                        }
                    }
                    if !dish.missingIngredients.isEmpty {
                        Label("Still need", systemImage: "cart.badge.plus")
                            .font(MaterialTheme.Typography.labelSmall)
                            .foregroundColor(MaterialTheme.Colors.error)
                            .padding(.top, 4)
                        FlowLayout(spacing: MaterialTheme.Spacing.xs) {
                            ForEach(dish.missingIngredients, id: \.self) {
                                TagChip(title: $0, color: MaterialTheme.Colors.error)
                            }
                        }
                    }
                }
                .padding(.top, MaterialTheme.Spacing.xs)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.low)
    }

    private func difficultyColor(_ d: String) -> Color {
        switch d.lowercased() {
        case "easy":   return MaterialTheme.Colors.easy
        case "hard":   return MaterialTheme.Colors.hard
        default:       return MaterialTheme.Colors.medium
        }
    }
}

// MARK: - Match Ring

struct MatchRing: View {
    let percentage: Int

    var color: Color {
        if percentage >= 80 { return MaterialTheme.Colors.success }
        if percentage >= 50 { return MaterialTheme.Colors.medium }
        return MaterialTheme.Colors.error
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 4)
            Circle()
                .trim(from: 0, to: CGFloat(percentage) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(percentage)%")
                .font(MaterialTheme.Typography.labelSmall)
                .foregroundColor(color)
        }
        .frame(width: 48, height: 48)
    }
}

// MARK: - Flow Layout (wrapping HStack)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        height = y + rowHeight
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
    }
}
