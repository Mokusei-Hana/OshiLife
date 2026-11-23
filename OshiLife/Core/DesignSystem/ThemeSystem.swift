import SwiftUI
import UIKit

struct AccentColorValue: Codable, Equatable, Sendable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    static let oshiLifeDefault = AccentColorValue(
        red: 0.784,
        green: 0.306,
        blue: 0.941,
        alpha: 1
    )

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(color: Color) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            self = .oshiLifeDefault
            return
        }

        self.init(
            red: Double(red),
            green: Double(green),
            blue: Double(blue),
            alpha: Double(alpha)
        )
    }

    var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    /// Relative luminance for picking legible foreground text on tinted fills.
    var relativeLuminance: Double {
        0.2126 * red + 0.7152 * green + 0.0722 * blue
    }

    var isValid: Bool {
        [red, green, blue, alpha].allSatisfy { $0.isFinite && (0...1).contains($0) }
    }
}

enum OshiColor: String, CaseIterable, Codable, Identifiable, Sendable {
    case white
    case blue
    case red
    case green
    case yellow
    case orange
    case pink
    case purple
    case aqua

    var id: String { rawValue }

    var displayName: LocalizedStringResource {
        switch self {
        case .white: "oshi_color.white"
        case .blue: "oshi_color.blue"
        case .red: "oshi_color.red"
        case .green: "oshi_color.green"
        case .yellow: "oshi_color.yellow"
        case .orange: "oshi_color.orange"
        case .pink: "oshi_color.pink"
        case .purple: "oshi_color.purple"
        case .aqua: "oshi_color.aqua"
        }
    }

    func primaryColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? .white
                : Color(red: 0.44, green: 0.46, blue: 0.54)
        }
        if self == .yellow && colorScheme == .light {
            return Color(red: 0.84, green: 0.58, blue: 0.02)
        }
        return baseColor
    }

    func swatchColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? Color(red: 0.94, green: 0.96, blue: 1.0)
                : Color(red: 0.86, green: 0.88, blue: 0.93)
        }
        return baseColor
    }

    func secondaryGlowColor(for colorScheme: ColorScheme) -> Color {
        switch self {
        case .white:
            colorScheme == .dark
                ? Color(red: 0.72, green: 0.80, blue: 0.98)
                : Color(red: 0.65, green: 0.70, blue: 0.82)
        case .blue: Color(red: 0.25, green: 0.66, blue: 1.0)
        case .red: Color(red: 1.0, green: 0.36, blue: 0.48)
        case .green: Color(red: 0.24, green: 0.84, blue: 0.54)
        case .yellow: Color(red: 1.0, green: 0.58, blue: 0.14)
        case .orange: Color(red: 1.0, green: 0.30, blue: 0.42)
        case .pink: Color(red: 0.82, green: 0.36, blue: 0.98)
        case .purple: Color(red: 0.96, green: 0.36, blue: 0.72)
        case .aqua: Color(red: 0.24, green: 0.56, blue: 0.98)
        }
    }

    func lightBackgroundColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? .white.opacity(0.14)
                : Color(red: 0.95, green: 0.95, blue: 0.97)
        }
        return baseColor.opacity(colorScheme == .dark ? 0.20 : 0.12)
    }

    func borderColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? .white.opacity(0.42)
                : Color(red: 0.76, green: 0.78, blue: 0.84)
        }
        return baseColor.opacity(colorScheme == .dark ? 0.56 : 0.38)
    }

    private var baseColor: Color {
        switch self {
        case .white: .white
        case .blue: Color(red: 0.12, green: 0.47, blue: 0.96)
        case .red: Color(red: 0.92, green: 0.18, blue: 0.26)
        case .green: Color(red: 0.14, green: 0.68, blue: 0.38)
        case .yellow: Color(red: 0.96, green: 0.72, blue: 0.08)
        case .orange: Color(red: 0.96, green: 0.43, blue: 0.12)
        case .pink: Color(red: 0.95, green: 0.30, blue: 0.60)
        case .purple: Color(red: 0.68, green: 0.30, blue: 0.94)
        case .aqua: Color(red: 0.04, green: 0.70, blue: 0.78)
        }
    }
}

struct ThemePalette: Sendable {
    let primary: Color
    let secondaryGlow: Color
    let background: Color
    let border: Color
    let onAccent: Color
    let colorScheme: ColorScheme

    var canvasTop: Color {
        colorScheme == .dark
            ? Color(red: 0.055, green: 0.055, blue: 0.085)
            : Color(red: 0.972, green: 0.969, blue: 0.988)
    }

    var canvasBottom: Color {
        colorScheme == .dark
            ? Color(red: 0.035, green: 0.035, blue: 0.055)
            : Color(red: 0.945, green: 0.945, blue: 0.968)
    }

    var surface: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.068)
            : Color.white.opacity(0.84)
    }

    var surfaceElevated: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.105)
            : Color.white.opacity(0.95)
    }

    var hairline: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.14)
            : Color.black.opacity(0.06)
    }

    var specularTop: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.22)
            : Color.white.opacity(0.92)
    }

    var cardShadow: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.42)
            : Color.black.opacity(0.07)
    }

    var accentGradient: LinearGradient {
        LinearGradient(
            colors: [primary, secondaryGlow],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum ThemeSystem {
    static let locationColor = Color(red: 0.12, green: 0.72, blue: 0.48)
    static let warningColor = Color.orange
    static let successColor = Color(red: 0.14, green: 0.72, blue: 0.42)
    static let errorColor = Color(red: 0.94, green: 0.24, blue: 0.30)

    static let defaultFallback = ThemePalette(
        primary: AccentColorValue.oshiLifeDefault.color,
        secondaryGlow: Color(red: 0.96, green: 0.36, blue: 0.72),
        background: AccentColorValue.oshiLifeDefault.color.opacity(0.14),
        border: AccentColorValue.oshiLifeDefault.color.opacity(0.45),
        onAccent: .white,
        colorScheme: .light
    )

    static func palette(
        for settings: AppSettings,
        colorScheme: ColorScheme
    ) -> ThemePalette {
        switch settings.accentColorMode {
        case .oshiLifeDefault:
            let base = AccentColorValue.oshiLifeDefault.color
            return ThemePalette(
                primary: base,
                secondaryGlow: Color(red: 0.96, green: 0.36, blue: 0.72),
                background: base.opacity(colorScheme == .dark ? 0.20 : 0.12),
                border: base.opacity(colorScheme == .dark ? 0.56 : 0.38),
                onAccent: .white,
                colorScheme: colorScheme
            )
        case .oshiColor:
            let primary = settings.oshiColor.primaryColor(for: colorScheme)
            let onAccent: Color = switch settings.oshiColor {
            case .white where colorScheme == .dark:
                .black
            case .yellow:
                colorScheme == .dark ? .black : .white
            default:
                .white
            }
            return ThemePalette(
                primary: primary,
                secondaryGlow: settings.oshiColor.secondaryGlowColor(for: colorScheme),
                background: settings.oshiColor.lightBackgroundColor(for: colorScheme),
                border: settings.oshiColor.borderColor(for: colorScheme),
                onAccent: onAccent,
                colorScheme: colorScheme
            )
        case .custom:
            let color = settings.customAccentColor.color
            let onAccent: Color = settings.customAccentColor.relativeLuminance > 0.68 ? .black : .white
            return ThemePalette(
                primary: color,
                secondaryGlow: color.opacity(0.75),
                background: color.opacity(colorScheme == .dark ? 0.20 : 0.12),
                border: color.opacity(colorScheme == .dark ? 0.56 : 0.38),
                onAccent: onAccent,
                colorScheme: colorScheme
            )
        }
    }
}

private struct OshiPaletteKey: EnvironmentKey {
    static let defaultValue: ThemePalette = ThemeSystem.defaultFallback
}

extension EnvironmentValues {
    var oshiPalette: ThemePalette {
        get { self[OshiPaletteKey.self] }
        set { self[OshiPaletteKey.self] = newValue }
    }
}
