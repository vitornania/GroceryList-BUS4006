// AppTheme.swift
// Premium taste tokens — emerald jewel on charcoal/zinc, diffusion shadows.

import SwiftUI
import UIKit

enum AppTheme {
    static let accent = Color("AccentColor")
    static let accentSoft = Color(light: Color(hex: 0xD1FAE5), dark: Color(hex: 0x064E3B).opacity(0.65))
    static let accentGlow = Color(hex: 0x34D399)

    static let secondaryText = Color(light: Color(hex: 0x71717A), dark: Color(hex: 0xA1A1AA))
    static let canvas = Color(light: Color(hex: 0xEEF2F0), dark: Color(hex: 0x09090B))
    static let surface = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x18181B))
    static let elevated = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x27272A))
    static let ink = Color(light: Color(hex: 0x14532D), dark: Color(hex: 0xECFDF5))
    static let danger = Color(hex: 0xE11D48)

    static let listSpring = Animation.spring(response: 0.42, dampingFraction: 0.84)
    static let flipSpring = Animation.spring(response: 0.5, dampingFraction: 0.7)
    static let floatSpring = Animation.easeInOut(duration: 2.6).repeatForever(autoreverses: true)

    static let cardRadius: CGFloat = 26
    static let heroRadius: CGFloat = 32

    static func categoryTint(_ category: GroceryCategory) -> Color {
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

    static func cardShadow() -> some View {
        Color.black.opacity(0.07)
    }
}

struct PremiumCardBackground: View {
    var radius: CGFloat = AppTheme.cardRadius
    var material: Bool = true

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(material ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(AppTheme.surface))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 24, y: 12)
            .shadow(color: AppTheme.accent.opacity(0.06), radius: 18, y: 6)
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
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
