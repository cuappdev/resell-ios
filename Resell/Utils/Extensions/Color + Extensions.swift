//
//  Color + Extensions.swift
//  Resell
//
//  Created by Andrew Gao on 12/1/26.
//

import SwiftUI

extension Color {

    /// A color that resolves to `light` in light mode and `dark` in dark mode,
    /// updating automatically when the interface style changes.
    init(light: Color, dark: Color) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    /// Shorthand for an sRGB color from 0–255 channel values.
    init(r: Double, g: Double, b: Double, opacity: Double = 1) {
        self.init(red: r / 255, green: g / 255, blue: b / 255, opacity: opacity)
    }

}
