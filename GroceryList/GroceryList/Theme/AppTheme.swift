// AppTheme.swift
// Taste-derived tokens from docs/DESIGN.md — emerald accent on zinc neutrals.
// Human-authored after design-taste adaptation for SwiftUI.

import SwiftUI
import UIKit

enum AppTheme {
    static let accent = Color("AccentColor")

    static let secondaryText = Color(light: Color(hex: 0x71717A), dark: Color(hex: 0xA1A1AA))
    static let canvas = Color(light: Color(hex: 0xF4F4F5), dark: Color(hex: 0x18181B))
    static let danger = Color(hex: 0xE11D48)

    static let listSpring = Animation.spring(response: 0.35, dampingFraction: 0.86)
}

private extension Color {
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
