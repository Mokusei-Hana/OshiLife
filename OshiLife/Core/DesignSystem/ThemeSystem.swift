import SwiftUI
import UIKit

struct AccentColorValue: Codable, Equatable, Sendable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    /// Tokyo Coral Rose (#FF4F6D) — modern Japanese editorial accent.
    static let oshiLifeDefault = AccentColorValue(
        red: 1.0,
        green: 0.310,
        blue: 0.427,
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
                ? Color(red: 0.96, green: 0.96, blue: 0.98)
                : Color(red: 0.30, green: 0.32, blue: 0.38)
        }
        if self == .yellow && colorScheme == .light {
            return Color(red: 0.80, green: 0.56, blue: 0.00)
        }
        return baseColor
    }

    func swatchColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? Color(red: 0.94, green: 0.95, blue: 0.98)
                : Color(red: 0.87, green: 0.88, blue: 0.91)
        }
        return baseColor
    }

    func lightBackgroundColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? .white.opacity(0.12)
                : Color(red: 0.93, green: 0.93, blue: 0.95)
        }
        return baseColor.opacity(colorScheme == .dark ? 0.16 : 0.10)
    }

    func borderColor(for colorScheme: ColorScheme) -> Color {
        if self == .white {
            return colorScheme == .dark
                ? .white.opacity(0.35)
                : Color(red: 0.74, green: 0.75, blue: 0.80)
        }
        return baseColor.opacity(colorScheme == .dark ? 0.45 : 0.30)
    }

    private var baseColor: Color {
        switch self {
        case .white: .white
        case .blue: Color(red: 0.14, green: 0.48, blue: 0.96)
        case .red: Color(red: 0.92, green: 0.22, blue: 0.28)
        case .green: Color(red: 0.13, green: 0.67, blue: 0.42)
        case .yellow: Color(red: 0.95, green: 0.72, blue: 0.08)
        case .orange: Color(red: 0.96, green: 0.45, blue: 0.14)
        case .pink: Color(red: 0.96, green: 0.32, blue: 0.54)
        case .purple: Color(red: 0.56, green: 0.35, blue: 0.92)
        case .aqua: Color(red: 0.04, green: 0.68, blue: 0.76)
        }
    }
}

struct ThemePalette: Sendable {
    let primary: Color
    let background: Color
    let border: Color
    let onAccent: Color
    let colorScheme: ColorScheme

    /// Clean Tokyo gallery paper (Light) / OLED obsidian charcoal (Dark).
    var canvas: Color {
        colorScheme == .dark
            ? Color(red: 0.047, green: 0.047, blue: 0.058)
            : Color(red: 0.965, green: 0.965, blue: 0.957)
    }

    /// Crisp elevated Bento card surface.
    var surface: Color {
        colorScheme == .dark
            ? Color(red: 0.094, green: 0.094, blue: 0.114)
            : Color.white
    }

    /// Subtle nested container / input field surface.
    var surfaceSubtle: Color {
        colorScheme == .dark
            ? Color(red: 0.133, green: 0.133, blue: 0.160)
            : Color(red: 0.949, green: 0.949, blue: 0.941)
    }

    /// High-contrast monochrome ink pill (Japanese editorial style).
    var ink: Color {
        colorScheme == .dark ? Color.white : Color(red: 0.09, green: 0.09, blue: 0.11)
    }

    var onInk: Color {
        colorScheme == .dark ? Color(red: 0.07, green: 0.07, blue: 0.09) : Color.white
    }

    /// Clean architectural hairline border.
    var hairline: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.095)
            : Color.black.opacity(0.07)
    }

    /// Subtle grounding shadow for cards.
    var cardShadow: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.32)
            : Color.black.opacity(0.045)
    }
}

enum ThemeSystem {
    static let locationColor = Color(red: 0.10, green: 0.68, blue: 0.45)
    static let warningColor = Color(red: 0.92, green: 0.56, blue: 0.12)
    static let successColor = Color(red: 0.13, green: 0.68, blue: 0.42)
    static let errorColor = Color(red: 0.92, green: 0.24, blue: 0.30)

    static let defaultFallback = ThemePalette(
        primary: AccentColorValue.oshiLifeDefault.color,
        background: AccentColorValue.oshiLifeDefault.color.opacity(0.10),
        border: AccentColorValue.oshiLifeDefault.color.opacity(0.30),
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
                background: base.opacity(colorScheme == .dark ? 0.16 : 0.10),
                border: base.opacity(colorScheme == .dark ? 0.45 : 0.30),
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
                background: color.opacity(colorScheme == .dark ? 0.16 : 0.10),
                border: color.opacity(colorScheme == .dark ? 0.45 : 0.30),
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
