//
//  UIApplication + Extensions.swift
//  Resell
//
//  Created by Richie Sun on 9/20/24.
//

import UIKit

extension UIApplication {

    /// Dismisses the keyboard and ends any text field editing when called
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    /// Overrides the light/dark style of every window, including sheets and alerts, so
    /// UIKit-backed chrome follows the choice too. `.unspecified` follows the device.
    func applyInterfaceStyle(_ style: UIUserInterfaceStyle) {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .forEach { $0.overrideUserInterfaceStyle = style }
    }
    
}
