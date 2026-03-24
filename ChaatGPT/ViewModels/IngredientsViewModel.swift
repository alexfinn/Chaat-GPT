import Foundation
import Combine

@MainActor
class IngredientsViewModel: ObservableObject {

    @Published var ingredients:     [String]          = []
    @Published var inputText:        String           = ""
    @Published var suggestionResult: SuggestionResult?
    @Published var isLoading:        Bool             = false
    @Published var errorMessage:     String?
    @Published var showError:        Bool             = false

    // Common Indian pantry staples shown as quick-add chips
    let suggestions = [
        "Onion", "Garlic", "Ginger", "Tomato", "Potato",
        "Chicken", "Paneer", "Spinach", "Cauliflower",
        "Cumin seeds", "Turmeric", "Red chili powder",
        "Garam masala", "Coriander", "Yogurt",
        "Basmati rice", "Lentils", "Butter", "Ghee",
        "Kasuri methi", "Mustard seeds", "Curry leaves",
        "Chickpeas", "Lamb", "Green chili",
    ]

    func addIngredient(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !ingredients.contains(where: { $0.lowercased() == trimmed.lowercased() }) else { return }
        ingredients.append(trimmed)
    }

    func addFromInput() {
        addIngredient(inputText)
        inputText = ""
    }

    func removeIngredient(_ name: String) {
        ingredients.removeAll { $0 == name }
    }

    func clearAll() {
        ingredients.removeAll()
        suggestionResult = nil
    }

    func findDishes() async {
        guard !ingredients.isEmpty else { return }
        isLoading      = true
        errorMessage   = nil
        suggestionResult = nil

        do {
            let result = try await ClaudeService.shared.suggestDishes(from: ingredients)
            suggestionResult = result
        } catch {
            errorMessage = error.localizedDescription
            showError    = true
        }

        isLoading = false
    }
}
