//
//  AppearancePreference.swift
//  Resell
//
//  Created by Andrew Gao on 12/1/26.
//

import UIKit

/// The user's chosen color scheme, persisted under `storageKey`.
enum AppearancePreference: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    static let storageKey = "appearancePreference"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// The window-level override; `.unspecified` follows the device setting.
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
}
