import SwiftUI

struct RecipesView: View {
    @StateObject private var vm      = RecipesViewModel()
    @EnvironmentObject var shoppingVM: ShoppingListViewModel
    @State private var showFilters    = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MaterialTheme.Spacing.lg) {

                    // Search bar
                    searchBar

                    // Category scroll
                    categoryScroller

                    // Filters row
                    filterRow

                    // Recipe list / grid
                    if vm.filteredRecipes.isEmpty {
                        emptyState
                    } else {
                        recipeList
                    }
                }
                .padding(.horizontal, MaterialTheme.Spacing.md)
                .padding(.bottom, MaterialTheme.Spacing.xxl)
            }
            .background(MaterialTheme.Colors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Indian Recipes")
                        .font(MaterialTheme.Typography.titleLarge)
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showFilters = true } label: {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(MaterialTheme.Colors.primary)
                    }
                }
            }
            .sheet(isPresented: $showFilters) { filterSheet }
        }
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(MaterialTheme.Colors.textHint)
            TextField("Search recipes, ingredients…", text: $vm.searchText)
                .font(MaterialTheme.Typography.bodyLarge)
            if !vm.searchText.isEmpty {
                Button { vm.searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(MaterialTheme.Colors.textHint)
                }
            }
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.md)
        .materialShadow(.low)
        .padding(.top, MaterialTheme.Spacing.sm)
    }

    // MARK: - Category Scroller

    private var categoryScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: MaterialTheme.Spacing.sm) {
                FilterChip(title: "All",
                           isSelected: vm.selectedCategory == nil) {
                    vm.selectedCategory = nil
                }

                ForEach(RecipeCategory.allCases) { cat in
                    FilterChip(title: cat.rawValue,
                               isSelected: vm.selectedCategory == cat) {
                        vm.selectedCategory = vm.selectedCategory == cat ? nil : cat
                    }
                }
            }
            .padding(.vertical, MaterialTheme.Spacing.xs)
            .padding(.horizontal, 2)
        }
    }

    // MARK: - Filter Row

    private var filterRow: some View {
        HStack {
            Text("\(vm.filteredRecipes.count) recipe\(vm.filteredRecipes.count == 1 ? "" : "s")")
                .font(MaterialTheme.Typography.labelMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)

            Spacer()

            Toggle(isOn: $vm.showVegOnly) {
                Label("Veg only", systemImage: "leaf.fill")
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.secondary)
            }
            .toggleStyle(.button)
            .tint(MaterialTheme.Colors.secondary)
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    // MARK: - Recipe List

    private var recipeList: some View {
        LazyVStack(spacing: MaterialTheme.Spacing.sm) {
            ForEach(vm.filteredRecipes) { recipe in
                NavigationLink(destination: RecipeDetailView(recipe: recipe).environmentObject(shoppingVM)) {
                    RecipeRow(recipe: recipe)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: MaterialTheme.Spacing.md) {
            Text("🍽️")
                .font(.system(size: 64))
            Text("No recipes found")
                .font(MaterialTheme.Typography.titleMedium)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
            Text("Try adjusting your search or filters.")
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
            SecondaryButton(title: "Clear Filters", icon: "xmark") {
                vm.clearFilters()
            }
            .frame(maxWidth: 200)
        }
        .padding(.top, MaterialTheme.Spacing.xxl)
        .multilineTextAlignment(.center)
    }

    // MARK: - Filter Sheet

    private var filterSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: MaterialTheme.Spacing.lg) {
                    // Region
                    VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                        Text("Region")
                            .font(MaterialTheme.Typography.titleSmall)
                            .foregroundColor(MaterialTheme.Colors.textPrimary)

                        FlowLayout(spacing: MaterialTheme.Spacing.sm) {
                            ForEach(IndianRegion.allCases) { region in
                                FilterChip(
                                    title: "\(region.flag) \(region.rawValue)",
                                    isSelected: vm.selectedRegion == region
                                ) {
                                    vm.selectedRegion = vm.selectedRegion == region ? nil : region
                                }
                            }
                        }
                    }

                    Divider()

                    // Dietary
                    VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
                        Text("Dietary")
                            .font(MaterialTheme.Typography.titleSmall)
                            .foregroundColor(MaterialTheme.Colors.textPrimary)

                        Toggle(isOn: $vm.showVegOnly) {
                            Label("Vegetarian only", systemImage: "leaf.fill")
                                .font(MaterialTheme.Typography.bodyMedium)
                        }
                        .tint(MaterialTheme.Colors.secondary)
                    }

                    Spacer()
                }
                .padding(MaterialTheme.Spacing.lg)
            }
            .background(MaterialTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") { vm.clearFilters() }
                        .foregroundColor(MaterialTheme.Colors.error)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { showFilters = false }
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
