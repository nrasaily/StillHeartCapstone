import SwiftUI

enum AppTypography {

    static let largeTitle = Font.largeTitle.bold()

    static let screenTitle = Font.title.bold()

    static let sectionTitle = Font.title2.weight(.semibold)

    static let headline = Font.headline

    static let body = Font.body

    static let caption = Font.caption

    static let button = Font.headline

    static let countdown = Font.system(
        size: 48,
        weight: .light,
        design: .rounded
    )
}
