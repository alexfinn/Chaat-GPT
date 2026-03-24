import Foundation
import Combine

@MainActor
class RecipesViewModel: ObservableObject {

    @Published var searchText:       String           = ""
    @Published var selectedCategory: RecipeCategory?
    @Published var selectedRegion:   IndianRegion?
    @Published var showVegOnly:      Bool             = false

    private let service = RecipeDataService.shared

    var allRecipes: [Recipe] { service.recipes }

    var filteredRecipes: [Recipe] {
        var result = service.search(searchText)

        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }
        if let reg = selectedRegion, reg != .all {
            result = result.filter { $0.region == reg || $0.region == .all }
        }
        if showVegOnly {
            result = result.filter { $0.isVegetarian }
        }
        return result
    }

    var featuredRecipes: [Recipe] {
        Array(allRecipes.shuffled().prefix(4))
    }

    func recipe(for id: UUID) -> Recipe? {
        allRecipes.first { $0.id == id }
    }

    func clearFilters() {
        searchText       = ""
        selectedCategory = nil
        selectedRegion   = nil
        showVegOnly      = false
    }
}
