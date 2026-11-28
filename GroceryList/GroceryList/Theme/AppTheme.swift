// AppTheme.swift
// Taste-derived tokens (design-taste-frontend → SwiftUI).
// Dials for polish pass: variance 4, motion 7, density 5 — emerald on zinc, no purple/neon.

import SwiftUI
import UIKit

enum AppTheme {
    static let accent = Color("AccentColor")
    static let accentSoft = Color(light: Color(hex: 0xD1FAE5), dark: Color(hex: 0x064E3B).opacity(0.55))

    static let secondaryText = Color(light: Color(hex: 0x71717A), dark: Color(hex: 0xA1A1AA))
    static let canvas = Color(light: Color(hex: 0xF4F4F5), dark: Color(hex: 0x18181B))
    static let surface = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x27272A))
    static let ink = Color(light: Color(hex: 0x18181B), dark: Color(hex: 0xFAFAFA))
    static let danger = Color(hex: 0xE11D48)

    /// Spring for list insert / delete / regroup (taste motion mid–high).
    static let listSpring = Animation.spring(response: 0.38, dampingFraction: 0.82)
    /// Punchier spring for 3D complete flip.
    static let flipSpring = Animation.spring(response: 0.48, dampingFraction: 0.72)
    /// Soft ambient float for empty-state hero.
    static let floatSpring = Animation.easeInOut(duration: 2.4).repeatForever(autoreverses: true)

    static func categoryTint(_ category: GroceryCategory) -> Color {
        // Single accent family — tints stay desaturated emerald/zinc variants (no rainbow / purple).
        switch category {
        case .produce: return Color(hex: 0x059669)
        case .dairy: return Color(hex: 0x0D9488)
        case .meatAndFish: return Color(hex: 0x047857)
        case .bakery: return Color(hex: 0x65A30D)
        case .frozen: return Color(hex: 0x0F766E)
        case .pantry: return Color(hex: 0x3F6212)
        case .beverages: return Color(hex: 0x115E59)
        case .household: return Color(hex: 0x52525B)
        case .other: return Color(hex: 0x71717A)
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }

    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}
