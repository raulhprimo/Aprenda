import SwiftUI

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        let length = hexSanitized.count
        switch length {
        case 6:
            self.init(
                red: Double((rgb & 0xFF0000) >> 16) / 255.0,
                green: Double((rgb & 0x00FF00) >> 8) / 255.0,
                blue: Double(rgb & 0x0000FF) / 255.0
            )
        case 8:
            self.init(
                red: Double((rgb & 0xFF000000) >> 24) / 255.0,
                green: Double((rgb & 0x00FF0000) >> 16) / 255.0,
                blue: Double((rgb & 0x0000FF00) >> 8) / 255.0,
                opacity: Double(rgb & 0x000000FF) / 255.0
            )
        default:
            return nil
        }
    }

    func toHex() -> String {
        let components = UIColor(self).cgColor.components ?? [0, 0, 0]
        let r = Int((components.count > 0 ? components[0] : 0) * 255)
        let g = Int((components.count > 1 ? components[1] : 0) * 255)
        let b = Int((components.count > 2 ? components[2] : 0) * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

// MARK: - App Theme System

enum AppTheme: String, CaseIterable, Identifiable {
    case lima
    case indigo
    case rosa
    case vermelho
    case ciano
    case amber

    var id: String { rawValue }

    var label: String {
        switch self {
        case .lima: return "Lima"
        case .indigo: return "Indigo"
        case .rosa: return "Rosa"
        case .vermelho: return "Vermelho"
        case .ciano: return "Ciano"
        case .amber: return "Âmbar"
        }
    }

    var primaryColor: Color {
        switch self {
        case .lima: return Color(hex: "#c2ff00")!
        case .indigo: return Color(hex: "#818cf8")!
        case .rosa: return Color(hex: "#f472b6")!
        case .vermelho: return Color(hex: "#f97316")!
        case .ciano: return Color(hex: "#22d3ee")!
        case .amber: return Color(hex: "#fbbf24")!
        }
    }

    var primaryDimmed: Color {
        primaryColor.opacity(0.15)
    }

    var swatch: Color {
        switch self {
        case .lima: return Color(hex: "#84cc16")!
        case .indigo: return Color(hex: "#6366f1")!
        case .rosa: return Color(hex: "#ec4899")!
        case .vermelho: return Color(hex: "#f97316")!
        case .ciano: return Color(hex: "#06b6d4")!
        case .amber: return Color(hex: "#f59e0b")!
        }
    }
}

// MARK: - Design Tokens

enum DS {
    // Backgrounds
    static let bg = Color(hex: "#1a1a1a")!
    static let cardBg = Color(hex: "#222222")!
    static let elevatedBg = Color(hex: "#2a2a2a")!
    static let inputBg = Color.white.opacity(0.11)
    static let surfaceBg = Color.white.opacity(0.05)

    // Text
    static let textPrimary = Color(hex: "#f7f7f7")!
    static let textSecondary = Color(hex: "#8c8c8c")!
    static let textTertiary = Color(hex: "#666666")!
    static let textMuted = Color.white.opacity(0.3)

    // Borders
    static let border = Color.white.opacity(0.09)
    static let borderSubtle = Color(hex: "#2e2e2e")!

    // Semantic
    static let destructive = Color(hex: "#ef4444")!
    static let success = Color(hex: "#22c55e")!
    static let warning = Color(hex: "#f59e0b")!

    // Chart palette
    static let chart1 = Color(hex: "#c2ff00")!
    static let chart2 = Color(hex: "#84cc16")!
    static let chart3 = Color(hex: "#4d7c0f")!
    static let chart4 = Color(hex: "#365314")!
    static let chart5 = Color(hex: "#1a2e05")!

    // Radius
    static let radiusSm: CGFloat = 4
    static let radiusMd: CGFloat = 6
    static let radiusLg: CGFloat = 8
    static let radiusXl: CGFloat = 12
    static let radius2xl: CGFloat = 16
    static let radius3xl: CGFloat = 20
}

// MARK: - Area color palette

enum AreaColors {
    static let palette: [String] = [
        "#3B82F6", "#10B981", "#F59E0B", "#8B5CF6", "#06B6D4",
        "#EF4444", "#84CC16", "#F97316", "#EC4899", "#0EA5E9",
        "#D97706", "#7C3AED", "#059669", "#DB2777", "#14B8A6"
    ]

    static func next(usedColors: [String]) -> String {
        let normalizedUsed = usedColors.map { $0.uppercased() }
        for color in palette {
            if !normalizedUsed.contains(color.uppercased()) {
                return color
            }
        }
        return palette[usedColors.count % palette.count]
    }
}
