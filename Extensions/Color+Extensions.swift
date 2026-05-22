//
//  Color+Extensions.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import SwiftUI
import UIKit

extension Color {

    static let backgroundDark = Color(red: 15/255, green: 18/255, blue: 35/255)
    static let placeholderText = Color.white.opacity(0.55)
    static let fieldBackground = Color.white.opacity(0.12)
    static let fieldBorder = Color.white.opacity(0.18)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: UInt64

        switch hex.count {
        case 6:
            (r, g, b) = (
                (int >> 16) & 0xFF,
                (int >> 8) & 0xFF,
                int & 0xFF
            )
        default:
            (r, g, b) = (255, 255, 255)
        }

        self.init(
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255
        )
    }

    var hexString: String {
        let components = UIColor(self).cgColor.components ?? [1, 1, 1]
        let red = components[safe: 0] ?? 1
        let green = components[safe: 1] ?? red
        let blue = components[safe: 2] ?? red

        return String(
            format: "%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }

    var readableForeground: Color {
        let components = UIColor(self).cgColor.components ?? [1, 1, 1]
        let red = components[safe: 0] ?? 1
        let green = components[safe: 1] ?? red
        let blue = components[safe: 2] ?? red
        let luminance = (0.299 * red) + (0.587 * green) + (0.114 * blue)

        return luminance > 0.58 ? .black : .white
    }
}

private extension Array where Element == CGFloat {
    subscript(safe index: Int) -> CGFloat? {
        indices.contains(index) ? self[index] : nil
    }
}
