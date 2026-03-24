import SwiftUI

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Material Theme
enum MaterialTheme {

    enum Colors {
        // Primary — Deep Saffron / Burnt Orange
        static let primary        = Color(hex: "E65100")
        static let primaryVariant = Color(hex: "BF360C")
        static let primaryLight   = Color(hex: "FF8A65")
        static let onPrimary      = Color.white

        // Secondary — Curry Leaf Green
        static let secondary        = Color(hex: "33691E")
        static let secondaryVariant = Color(hex: "1B5E20")
        static let secondaryLight   = Color(hex: "85BB5C")
        static let onSecondary      = Color.white

        // Background — Turmeric tint
        static let background   = Color(hex: "FFFDE7")
        static let onBackground = Color(hex: "212121")

        // Surface
        static let surface   = Color.white
        static let onSurface = Color(hex: "212121")

        // Accent — Marigold
        static let accent     = Color(hex: "F9A825")
        static let accentDark = Color(hex: "F57F17")

        // Semantic
        static let error   = Color(hex: "B00020")
        static let success = Color(hex: "2E7D32")

        // Text
        static let textPrimary   = Color(hex: "212121")
        static let textSecondary = Color(hex: "757575")
        static let textHint      = Color(hex: "9E9E9E")

        // UI Chrome
        static let divider       = Color(hex: "E0E0E0")
        static let chipBg        = Color(hex: "FFE0B2")
        static let chipBorder    = Color(hex: "FFAB40")
        static let cardBg        = Color.white

        // Difficulty
        static let easy   = Color(hex: "388E3C")
        static let medium = Color(hex: "F57C00")
        static let hard   = Color(hex: "C62828")
    }

    enum Typography {
        static let displayLarge   = Font.system(size: 36, weight: .bold)
        static let displayMedium  = Font.system(size: 32, weight: .bold)
        static let headlineLarge  = Font.system(size: 28, weight: .bold)
        static let headlineMedium = Font.system(size: 24, weight: .semibold)
        static let headlineSmall  = Font.system(size: 20, weight: .semibold)
        static let titleLarge     = Font.system(size: 20, weight: .medium)
        static let titleMedium    = Font.system(size: 16, weight: .semibold)
        static let titleSmall     = Font.system(size: 14, weight: .semibold)
        static let bodyLarge      = Font.system(size: 16, weight: .regular)
        static let bodyMedium     = Font.system(size: 14, weight: .regular)
        static let bodySmall      = Font.system(size: 12, weight: .regular)
        static let labelLarge     = Font.system(size: 14, weight: .medium)
        static let labelMedium    = Font.system(size: 12, weight: .medium)
        static let labelSmall     = Font.system(size: 11, weight: .medium)
    }

    enum Spacing {
        static let xxs: CGFloat =  2
        static let xs:  CGFloat =  4
        static let sm:  CGFloat =  8
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let xs:   CGFloat =  4
        static let sm:   CGFloat =  8
        static let md:   CGFloat = 12
        static let lg:   CGFloat = 16
        static let xl:   CGFloat = 24
        static let full: CGFloat = 100
    }

    struct ShadowStyle {
        let color: Color; let radius: CGFloat; let x: CGFloat; let y: CGFloat
        static let low      = ShadowStyle(color: .black.opacity(0.08), radius:  2, x: 0, y: 1)
        static let medium   = ShadowStyle(color: .black.opacity(0.12), radius:  6, x: 0, y: 2)
        static let high     = ShadowStyle(color: .black.opacity(0.16), radius: 12, x: 0, y: 4)
        static let elevated = ShadowStyle(color: .black.opacity(0.20), radius: 20, x: 0, y: 8)
    }
}

// MARK: - View Helpers
extension View {
    func materialShadow(_ style: MaterialTheme.ShadowStyle = .medium) -> some View {
        shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }

    func materialCard(padding: CGFloat = MaterialTheme.Spacing.md,
                      radius: CGFloat  = MaterialTheme.Radius.md) -> some View {
        self
            .padding(padding)
            .background(MaterialTheme.Colors.cardBg)
            .cornerRadius(radius)
            .materialShadow()
    }
}
