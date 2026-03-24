import Foundation

enum ShoppingCategory: String, CaseIterable, Codable, Identifiable {
    case produce    = "Fresh Produce"
    case dairy      = "Dairy & Paneer"
    case meat       = "Meat & Poultry"
    case spices     = "Spices & Herbs"
    case dryGoods   = "Dry Goods & Lentils"
    case condiments = "Condiments & Oils"
    case other      = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .produce:    return "leaf.fill"
        case .dairy:      return "drop.fill"
        case .meat:       return "flame.fill"
        case .spices:     return "star.fill"
        case .dryGoods:   return "bag.fill"
        case .condiments: return "drop.circle.fill"
        case .other:      return "cart.fill"
        }
    }
}

struct ShoppingItem: Identifiable, Codable, Hashable {
    var id         = UUID()
    var name:        String
    var amount:      String
    var isChecked:   Bool           = false
    var recipeId:    UUID?
    var recipeName:  String?
    var category:    ShoppingCategory

    init(name: String, amount: String,
         recipeId: UUID? = nil, recipeName: String? = nil,
         category: ShoppingCategory = .other) {
        self.name       = name
        self.amount     = amount
        self.recipeId   = recipeId
        self.recipeName = recipeName
        self.category   = category
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: Self, r: Self) -> Bool { l.id == r.id }
}
