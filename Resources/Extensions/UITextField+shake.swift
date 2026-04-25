//
//  UIText.swift
//  TaskTracker
//
//  Created by Ground 4 on 11/03/26.
//

import UIKit

extension UITextField {
    func shake() {
        let animation = CAKeyframeAnimation(keyPath: "position.x")
        animation.values = [0, 10, -10, 10, 0]
        animation.keyTimes = [0, 0.16, 0.5, 0.83, 1]
        animation.duration = 0.4
        animation.isAdditive = true
        layer.add(animation, forKey: "shake")
        print("i am shake animation")
    }
}
