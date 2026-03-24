import SwiftUI

struct ShoppingListView: View {
    @EnvironmentObject var vm: ShoppingListViewModel
    @State private var showAddSheet      = false
    @State private var showClearConfirm  = false
    @State private var newItemName       = ""
    @State private var newItemAmount     = ""
    @State private var newItemCategory   = ShoppingCategory.other

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if vm.items.isEmpty {
                        emptyState
                    } else {
                        listContent
                    }
                }
                .background(MaterialTheme.Colors.background.ignoresSafeArea())

                // FAB
                FAB(icon: "plus") { showAddSheet = true }
                    .padding(MaterialTheme.Spacing.lg)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Shopping List")
                        .font(MaterialTheme.Typography.titleLarge)
                        .foregroundColor(MaterialTheme.Colors.primary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !vm.items.isEmpty {
                        Menu {
                            Button(role: .destructive) { vm.clearChecked() } label: {
                                Label("Remove checked", systemImage: "checkmark.circle")
                            }
                            Button(role: .destructive) { showClearConfirm = true } label: {
                                Label("Clear all", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundColor(MaterialTheme.Colors.primary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) { addItemSheet }
            .confirmationDialog("Clear all items?", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("Clear All", role: .destructive) { vm.clearAll() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - List Content

    private var listContent: some View {
        ScrollView {
            VStack(spacing: MaterialTheme.Spacing.md) {
                // Progress card
                progressCard

                // Grouped items
                ForEach(vm.groupedItems, id: \.0) { category, items in
                    categorySection(category: category, items: items)
                }

                // Checked items
                if !vm.checkedItems.isEmpty {
                    checkedSection
                }

                Spacer(minHeight: 80) // FAB clearance
            }
            .padding(.horizontal, MaterialTheme.Spacing.md)
            .padding(.vertical, MaterialTheme.Spacing.md)
        }
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        HStack(spacing: MaterialTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: MaterialTheme.Spacing.xs) {
                Text("\(vm.checkedItems.count) of \(vm.items.count) items")
                    .font(MaterialTheme.Typography.titleSmall)
                    .foregroundColor(MaterialTheme.Colors.textPrimary)
                Text(progressMessage)
                    .font(MaterialTheme.Typography.bodySmall)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(MaterialTheme.Colors.divider)
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [MaterialTheme.Colors.secondary, MaterialTheme.Colors.secondaryLight],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * vm.completionPercentage, height: 6)
                            .animation(.easeInOut(duration: 0.3), value: vm.completionPercentage)
                    }
                }
                .frame(height: 6)
                .padding(.top, 4)
            }

            // Circle progress
            ZStack {
                Circle()
                    .stroke(MaterialTheme.Colors.divider, lineWidth: 5)
                Circle()
                    .trim(from: 0, to: vm.completionPercentage)
                    .stroke(MaterialTheme.Colors.secondary,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: vm.completionPercentage)
                Text("\(Int(vm.completionPercentage * 100))%")
                    .font(MaterialTheme.Typography.labelSmall)
                    .foregroundColor(MaterialTheme.Colors.secondary)
            }
            .frame(width: 52, height: 52)
        }
        .padding(MaterialTheme.Spacing.md)
        .background(MaterialTheme.Colors.surface)
        .cornerRadius(MaterialTheme.Radius.lg)
        .materialShadow(.medium)
    }

    private var progressMessage: String {
        let pct = vm.completionPercentage
        if pct == 0    { return "Let's get shopping! 🛒" }
        if pct < 0.5   { return "Good start — keep going!" }
        if pct < 1.0   { return "Almost there! 🎉" }
        return "All done! Time to cook! 🍳"
    }

    // MARK: - Category Section

    private func categorySection(category: ShoppingCategory, items: [ShoppingItem]) -> some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            HStack(spacing: MaterialTheme.Spacing.xs) {
                Image(systemName: category.icon)
                    .font(.system(size: 13))
                    .foregroundColor(MaterialTheme.Colors.primary)
                Text(category.rawValue)
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
            }

            VStack(spacing: 1) {
                ForEach(items) { item in
                    ShoppingItemRow(item: item, onToggle: { vm.toggleItem(item) }, onDelete: { vm.removeItem(item) })
                }
            }
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(MaterialTheme.Radius.md)
            .materialShadow(.low)
        }
    }

    // MARK: - Checked Section

    private var checkedSection: some View {
        VStack(alignment: .leading, spacing: MaterialTheme.Spacing.sm) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(MaterialTheme.Colors.success)
                Text("In the basket (\(vm.checkedItems.count))")
                    .font(MaterialTheme.Typography.labelMedium)
                    .foregroundColor(MaterialTheme.Colors.textSecondary)
                Spacer()
                Button("Remove") { vm.clearChecked() }
                    .font(MaterialTheme.Typography.labelSmall)
                    .foregroundColor(MaterialTheme.Colors.error)
            }

            VStack(spacing: 1) {
                ForEach(vm.checkedItems) { item in
                    ShoppingItemRow(item: item, onToggle: { vm.toggleItem(item) }, onDelete: { vm.removeItem(item) })
                }
            }
            .background(MaterialTheme.Colors.surface)
            .cornerRadius(MaterialTheme.Radius.md)
            .materialShadow(.low)
            .opacity(0.65)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: MaterialTheme.Spacing.lg) {
            Text("🛒")
                .font(.system(size: 80))
                .padding(.top, 60)
            Text("Your list is empty")
                .font(MaterialTheme.Typography.headlineSmall)
                .foregroundColor(MaterialTheme.Colors.textPrimary)
            Text("Tap + to add items manually, or add a whole recipe's ingredients from the Recipes tab.")
                .font(MaterialTheme.Typography.bodyMedium)
                .foregroundColor(MaterialTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, MaterialTheme.Spacing.xxl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Add Item Sheet

    private var addItemSheet: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Item name", text: $newItemName)
                    TextField("Amount (e.g. 2 cups)", text: $newItemAmount)
                }
                Section("Category") {
                    Picker("Category", selection: $newItemCategory) {
                        ForEach(ShoppingCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { showAddSheet = false }
                        .foregroundColor(MaterialTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let name = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !name.isEmpty else { return }
                        vm.addItem(name: name, amount: newItemAmount.isEmpty ? "1" : newItemAmount, category: newItemCategory)
                        newItemName = ""; newItemAmount = ""; newItemCategory = .other
                        showAddSheet = false
                    }
                    .font(MaterialTheme.Typography.labelLarge)
                    .foregroundColor(MaterialTheme.Colors.primary)
                    .disabled(newItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Shopping Item Row

struct ShoppingItemRow: View {
    let item: ShoppingItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: MaterialTheme.Spacing.md) {
            Button(action: onToggle) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(item.isChecked ? MaterialTheme.Colors.success : MaterialTheme.Colors.divider)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(MaterialTheme.Typography.bodyMedium)
                    .foregroundColor(item.isChecked ? MaterialTheme.Colors.textHint : MaterialTheme.Colors.textPrimary)
                    .strikethrough(item.isChecked, color: MaterialTheme.Colors.textHint)

                if let recipe = item.recipeName {
                    Text("For: \(recipe)")
                        .font(MaterialTheme.Typography.bodySmall)
                        .foregroundColor(MaterialTheme.Colors.textHint)
                }
            }

            Spacer()

            Text(item.amount)
                .font(MaterialTheme.Typography.labelMedium)
                .foregroundColor(item.isChecked ? MaterialTheme.Colors.textHint : MaterialTheme.Colors.primary)
        }
        .padding(.horizontal, MaterialTheme.Spacing.md)
        .padding(.vertical, MaterialTheme.Spacing.sm + 2)
        .background(MaterialTheme.Colors.surface)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
        .animation(.easeInOut(duration: 0.15), value: item.isChecked)
    }
}
