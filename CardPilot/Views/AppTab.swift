import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case bestCard
    case cards
    case offers
    case annualFee
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bestCard:
            return "Best Card"
        case .cards:
            return "My Cards"
        case .offers:
            return "Offers"
        case .annualFee:
            return "Annual Fees"
        case .settings:
            return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .bestCard:
            return "sparkles.rectangle.stack"
        case .cards:
            return "creditcard"
        case .offers:
            return "tag"
        case .annualFee:
            return "calendar.badge.clock"
        case .settings:
            return "gearshape"
        }
    }
}
