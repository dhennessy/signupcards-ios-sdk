import SwiftUI

extension SignupCardCorners {
    /// For the card itself, which looks wrong if it is fully rounded.
    var cardRadius: Double {
        switch self {
        case .square: 0
        case .rounded: 16
        case .pill: 28
        }
    }

    var controlRadius: Double {
        switch self {
        case .square: 0
        case .rounded: 10
        case .pill: 100
        }
    }

    var buttonShape: ButtonBorderShape {
        self == .pill ? .capsule : .roundedRectangle(radius: controlRadius)
    }
}
