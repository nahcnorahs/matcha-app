import SwiftUI

// MARK: - Font Extensions
extension Font {
    // Space Grotesk — structure (section headers, spot names, stats)
    // Variable font registered under preferred family "Space Grotesk"
    static func spaceGrotesk(_ size: CGFloat, weight: SpaceGroteskWeight = .regular) -> Font {
        .custom(weight.fontName, size: size)
    }

    // Fraunces — warmth (hero moments, app name, featured cards)
    // Variable font registered under preferred family "Fraunces"
    static func fraunces(_ size: CGFloat) -> Font {
        .custom("Fraunces", size: size)
    }

    // Nunito — readability (body text, labels, captions)
    // Variable font registered under preferred family "Nunito"
    static func nunito(_ size: CGFloat, weight: NunitoWeight = .regular) -> Font {
        .custom(weight.fontName, size: size)
    }

    // MARK: - Semantic Tokens
    static let matchaHero      = Font.fraunces(34)
    static let matchaTitle     = Font.spaceGrotesk(20, weight: .bold)
    static let matchaHeadline  = Font.spaceGrotesk(16, weight: .semiBold)
    static let matchaBody      = Font.nunito(15)
    static let matchaCaption   = Font.nunito(12)
    static let matchaStat      = Font.spaceGrotesk(24, weight: .bold)
}

// MARK: - Space Grotesk Weights
// Variable font: SpaceGrotesk-VariableFont_wght.ttf
// Preferred family: "Space Grotesk" | Named instances: Light(300), Regular(400), Medium(500), Bold(700)
enum SpaceGroteskWeight {
    case regular, medium, semiBold, bold

    var fontName: String {
        switch self {
        case .regular:  return "Space Grotesk"
        case .medium:   return "Space Grotesk Medium"
        case .semiBold: return "Space Grotesk SemiBold"
        case .bold:     return "Space Grotesk Bold"
        }
    }
}

// MARK: - Nunito Weights
// Variable font: Nunito-VariableFont_wght.ttf
// Preferred family: "Nunito" | Named instances: ExtraLight(200), Light(300), Regular(400),
//                             Medium(500), SemiBold(600), Bold(700), ExtraBold(800), Black(900)
enum NunitoWeight {
    case regular, medium, semiBold, bold

    var fontName: String {
        switch self {
        case .regular:  return "Nunito"
        case .medium:   return "Nunito Medium"
        case .semiBold: return "Nunito SemiBold"
        case .bold:     return "Nunito Bold"
        }
    }
}
