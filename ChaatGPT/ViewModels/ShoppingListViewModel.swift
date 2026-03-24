import Foundation
import Combine

@MainActor
class ShoppingListViewModel: ObservableObject {

    @Published var items: [ShoppingItem] = [] {
        didSet { save() }
    }

    private let storageKey = "shopping_list"

    init() { load() }

    // MARK: - Computed

    var uncheckedItems: [ShoppingItem] { items.filter { !$0.isChecked } }
    var checkedItems:   [ShoppingItem] { items.filter {  $0.isChecked } }

    var groupedItems: [(ShoppingCategory, [ShoppingItem])] {
        let unchecked = uncheckedItems
        let dict = Dictionary(grouping: unchecked, by: \.category)
        return ShoppingCategory.allCases
            .compactMap { cat -> (ShoppingCategory, [ShoppingItem])? in
                guard let group = dict[cat], !group.isEmpty else { return nil }
                return (cat, group)
            }
    }

    var completionPercentage: Double {
        guard !items.isEmpty else { return 0 }
        return Double(checkedItems.count) / Double(items.count)
    }

    // MARK: - Actions

    func addItem(name: String, amount: String, category: ShoppingCategory = .other,
                 recipeId: UUID? = nil, recipeName: String? = nil) {
        let item = ShoppingItem(name: name, amount: amount,
                                recipeId: recipeId, recipeName: recipeName,
                                category: category)
        items.append(item)
    }

    func addFromRecipe(_ recipe: Recipe) {
        for ingredient in recipe.ingredients {
            // Avoid duplicates from the same recipe
            guard !items.contains(where: { $0.name.lowercased() == ingredient.name.lowercased() && $0.recipeId == recipe.id }) else { continue }
            let category = guessCategory(for: ingredient.name)
            addItem(name: ingredient.name, amount: ingredient.amount,
                    category: category, recipeId: recipe.id, recipeName: recipe.name)
        }
    }

    func toggleItem(_ item: ShoppingItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].isChecked.toggle()
    }

    func removeItem(_ item: ShoppingItem) {
        items.removeAll { $0.id == item.id }
    }

    func removeRecipe(_ recipeId: UUID) {
        items.removeAll { $0.recipeId == recipeId }
    }

    func clearChecked() {
        items.removeAll { $0.isChecked }
    }

    func clearAll() {
        items.removeAll()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([ShoppingItem].self, from: data)
        else { return }
        items = decoded
    }

    // MARK: - Helpers

    private func guessCategory(for name: String) -> ShoppingCategory {
        let n = name.lowercased()
        if n.contains("paneer") || n.contains("cream") || n.contains("yogurt") || n.contains("milk") || n.contains("butter") || n.contains("ghee") { return .dairy }
        if n.contains("chicken") || n.contains("lamb") || n.contains("mutton") || n.contains("prawn") || n.contains("meat") { return .meat }
        if n.contains("onion") || n.contains("tomato") || n.contains("potato") || n.contains("spinach") || n.contains("cauliflower") || n.contains("pepper") || n.contains("ginger") || n.contains("garlic") || n.contains("chili") || n.contains("mint") || n.contains("cilantro") || n.contains("curry leaves") { return .produce }
        if n.contains("cumin") || n.contains("turmeric") || n.contains("garam") || n.contains("coriander") || n.contains("masala") || n.contains("chili powder") || n.contains("fenugreek") || n.contains("kasuri") || n.contains("saffron") || n.contains("cardamom") || n.contains("clove") || n.contains("cinnamon") || n.contains("bay") || n.contains("asafoetida") || n.contains("hing") || n.contains("ajwain") || n.contains("mustard") { return .spices }
        if n.contains("rice") || n.contains("flour") || n.contains("dal") || n.contains("lentil") || n.contains("chickpea") || n.contains("kidney bean") || n.contains("urad") || n.contains("maida") { return .dryGoods }
        if n.contains("oil") || n.contains("salt") || n.contains("sugar") || n.contains("lemon") || n.contains("vinegar") || n.contains("rose water") || n.contains("kewra") { return .condiments }
        return .other
    }
}
