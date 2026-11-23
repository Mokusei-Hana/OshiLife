import SwiftUI

enum DesignRadius {
    static let hero: CGFloat = 28
    static let large: CGFloat = 24
    static let medium: CGFloat = 18
    static let small: CGFloat = 12
    static let chip: CGFloat = 10
}

enum DesignSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum DesignMotion {
    static let snappy: Animation = .spring(response: 0.34, dampingFraction: 0.82)
    static let bouncy: Animation = .spring(response: 0.40, dampingFraction: 0.72)
    static let smooth: Animation = .spring(response: 0.46, dampingFraction: 0.88)
    static let quick: Animation = .easeOut(duration: 0.18)
}
