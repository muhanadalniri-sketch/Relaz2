
import SwiftUI

enum DesignTokens {
    // Feature flag
    static var useSemanticStatusColors: Bool = true
    
    // Oman Oil Blues
    struct Blue {
        static let light = Color(hex: "#66B2FF")
        static let base = Color(hex: "#1E90FF")
        static let deep = Color(hex: "#0066CC")
    }
    // NAMA Reds
    struct Red {
        static let light = Color(hex: "#FF6B6B")
        static let base = Color(hex: "#FF3B30")
        static let deep = Color(hex: "#C62828")
    }
    // Semantic
    struct Semantic {
        static let open = Color(hex: "#3A86FF") // blue
        static let wait = Color(hex: "#FF9500") // amber
        static let approved = Color(hex: "#34C759") // green
        static let completed = Color(hex: "#5856D6") // indigo
        static let textPrimary = Color.primary
        static let bg = Color(UIColor.systemBackground)
    }
    // Shadows (inner)
    struct InnerShadow {
        static let idleBlur: CGFloat = 12
        static let idleOpacity: Double = 0.14
        static let pressedBlur: CGFloat = 9
        static let pressedOpacity: Double = 0.20
    }
    // Animation Tokens
    struct Anim {
        static let pressDuration: Double = 0.18
        static let pressScale: CGFloat = 0.98
        static let pressTiltDegRange: ClosedRange<Double> = 2.0...4.0
        static let gradientAngleDelta: ClosedRange<Double> = 8.0...14.0
        static let gradientBrightnessDelta: ClosedRange<Double> = 0.05...0.08
        static let navGradientShift: Double = 0.40 // 300–450ms
        static let parallaxY: ClosedRange<CGFloat> = 6.0...12.0
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

struct ThemedGradient: View {
    @Environment(\.appTheme) var appTheme
    var angle: Angle
    
    var body: some View {
        LinearGradient(gradient: Gradient(colors: colors),
                       startPoint: UnitPoint(x: 0.5 - 0.5 * cos(angle.radians),
                                             y: 0.5 - 0.5 * sin(angle.radians)),
                       endPoint: UnitPoint(x: 0.5 + 0.5 * cos(angle.radians),
                                           y: 0.5 + 0.5 * sin(angle.radians)))
    }
    
    private var colors: [Color] {
        switch appTheme {
        case .omanOil:
            return [DesignTokens.Blue.light, DesignTokens.Blue.base, DesignTokens.Blue.deep]
        case .nama:
            return [DesignTokens.Red.light, DesignTokens.Red.base, DesignTokens.Red.deep]
        }
    }
}
