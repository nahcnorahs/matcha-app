import SwiftUI

extension Color {
    // MARK: - Primary Palette
    static let matchaOlive = Color(hex: "76845b")       // Primary, active states, filled buttons
    static let warmSand = Color(hex: "d8d3b3")           // Backgrounds, card surfaces
    static let clayBrown = Color(hex: "603314")          // Text, icons, headings
    static let stoneGrey = Color(hex: "b1b7be")          // Secondary text, dividers, inactive

    // MARK: - Derived
    static let screenBackground = Color(hex: "efe9d4")   // Lightened WarmSand for screens
    static let cardBackground = Color(hex: "d8d3b3")
    static let shadowColor = Color(hex: "603314").opacity(0.08)

    // MARK: - Rating Chips
    static let tasteChip = Color.matchaOlive
    static let priceChip = Color(hex: "8a5a3a")
    static let presentationChip = Color.stoneGrey

    // MARK: - Hex initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 0; g = 0; b = 0
        }
        self.init(red: r, green: g, blue: b)
    }
}
