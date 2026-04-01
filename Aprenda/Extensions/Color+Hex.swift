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
        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

// Palette for auto-assigning colors to new areas
enum AreaColors {
    static let palette: [String] = [
        "#84cc16", "#06b6d4", "#8b5cf6", "#f43f5e",
        "#f97316", "#14b8a6", "#6366f1", "#ec4899",
        "#eab308", "#22c55e", "#3b82f6", "#a855f7",
        "#ef4444", "#10b981", "#0ea5e9", "#d946ef"
    ]

    static func next(usedColors: [String]) -> String {
        for color in palette {
            if !usedColors.contains(color) {
                return color
            }
        }
        return palette.randomElement() ?? "#84cc16"
    }
}
