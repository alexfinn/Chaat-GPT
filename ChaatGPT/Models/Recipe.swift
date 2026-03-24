import Foundation
import SwiftUI

// MARK: - Enums

enum RecipeCategory: String, CaseIterable, Codable, Identifiable {
    case mainCourse  = "Main Course"
    case starter     = "Starter"
    case snack       = "Snack"
    case dessert     = "Dessert"
    case bread       = "Bread"
    case rice        = "Rice & Biryani"
    case dal         = "Dal & Lentils"
    case condiment   = "Chutney & Sides"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .mainCourse: return "fork.knife"
        case .starter:    return "flame"
        case .snack:      return "bag"
        case .dessert:    return "birthday.cake"
        case .bread:      return "circle.grid.2x1"
        case .rice:       return "circle.grid.3x3"
        case .dal:        return "drop.circle"
        case .condiment:  return "leaf"
        }
    }

    var color: Color {
        switch self {
        case .mainCourse: return Color(hex: "E65100")
        case .starter:    return Color(hex: "C62828")
        case .snack:      return Color(hex: "F57F17")
        case .dessert:    return Color(hex: "AD1457")
        case .bread:      return Color(hex: "6D4C41")
        case .rice:       return Color(hex: "558B2F")
        case .dal:        return Color(hex: "0277BD")
        case .condiment:  return Color(hex: "2E7D32")
        }
    }
}

enum IndianRegion: String, CaseIterable, Codable, Identifiable {
    case north = "North India"
    case south = "South India"
    case east  = "East India"
    case west  = "West India"
    case all   = "Pan Indian"

    var id: String { rawValue }

    var flag: String {
        switch self {
        case .north: return "🏔️"
        case .south: return "🌴"
        case .east:  return "🌊"
        case .west:  return "🏜️"
        case .all:   return "🇮🇳"
        }
    }
}

enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case easy   = "Easy"
    case medium = "Medium"
    case hard   = "Hard"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .easy:   return Color(hex: "388E3C")
        case .medium: return Color(hex: "F57C00")
        case .hard:   return Color(hex: "C62828")
        }
    }
}

// MARK: - Models

struct RecipeIngredient: Identifiable, Codable, Hashable {
    var id        = UUID()
    let name:       String
    let amount:     String
    let isOptional: Bool

    init(name: String, amount: String, isOptional: Bool = false) {
        self.name       = name
        self.amount     = amount
        self.isOptional = isOptional
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: Self, r: Self) -> Bool { l.id == r.id }
}

struct Recipe: Identifiable, Codable, Hashable {
    let id:           UUID
    let name:         String
    let description:  String
    let category:     RecipeCategory
    let region:       IndianRegion
    let difficulty:   Difficulty
    let prepTime:     Int   // minutes
    let cookTime:     Int   // minutes
    let servings:     Int
    let ingredients:  [RecipeIngredient]
    let steps:        [String]
    let tags:         [String]
    let isVegetarian: Bool
    let isVegan:      Bool
    let spiceLevel:   Int   // 1–5

    var totalTime: Int { prepTime + cookTime }

    var timeString: String {
        let t = totalTime
        if t < 60 { return "\(t) min" }
        let h = t / 60; let m = t % 60
        return m > 0 ? "\(h)h \(m)m" : "\(h)h"
    }

    var spiceEmoji: String {
        switch spiceLevel {
        case 1: return "🌶"
        case 2: return "🌶🌶"
        case 3: return "🌶🌶🌶"
        case 4: return "🌶🌶🌶🌶"
        default: return "🌶🌶🌶🌶🌶"
        }
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: Self, r: Self) -> Bool { l.id == r.id }
}
