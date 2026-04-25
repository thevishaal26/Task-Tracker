//
//  UIColor+Hex.swift
//  TaskTracker
//
//  Created by Ground 4 on 11/03/26.
//
import UIKit

extension UIColor {

    convenience init?(hex: String) {

        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        let r, g, b: CGFloat

        if hexSanitized.count == 6 {

            r = CGFloat((rgb & 0xFF0000) >> 16) / 255
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255
            b = CGFloat(rgb & 0x0000FF) / 255

        } else {
            return nil
        }

        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}
