import Foundation

enum CardNetwork: String, Codable, CaseIterable, Identifiable, Sendable {
    case visa
    case mastercard
    case amex
    case unionPay
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .visa:
            return "Visa"
        case .mastercard:
            return "Mastercard"
        case .amex:
            return "Amex"
        case .unionPay:
            return "UnionPay"
        case .other:
            return "Other"
        }
    }
}

enum MerchantCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case dining
    case grocery
    case gas
    case travel
    case hotel
    case airline
    case onlineShopping
    case general
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dining:
            return "Dining"
        case .grocery:
            return "Grocery"
        case .gas:
            return "Gas"
        case .travel:
            return "Travel"
        case .hotel:
            return "Hotel"
        case .airline:
            return "Airline"
        case .onlineShopping:
            return "Online Shopping"
        case .general:
            return "General"
        case .other:
            return "Other"
        }
    }
}

enum PaymentChannel: String, Codable, CaseIterable, Identifiable, Sendable {
    case physicalCard
    case applePay
    case online
    case alipay
    case wechatPay
    case paypal
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .physicalCard:
            return "Physical Card"
        case .applePay:
            return "Apple Pay"
        case .online:
            return "Online"
        case .alipay:
            return "Alipay"
        case .wechatPay:
            return "WeChat Pay"
        case .paypal:
            return "PayPal"
        case .other:
            return "Other"
        }
    }
}

enum RewardType: String, Codable, CaseIterable, Identifiable, Sendable {
    case cashback
    case points
    case miles

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cashback:
            return "Cashback"
        case .points:
            return "Points"
        case .miles:
            return "Miles"
        }
    }
}

enum OfferRewardType: String, Codable, CaseIterable, Identifiable, Sendable {
    case statementCredit
    case cashback
    case bonusPoints
    case bonusMiles

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .statementCredit:
            return "Statement Credit"
        case .cashback:
            return "Cashback"
        case .bonusPoints:
            return "Bonus Points"
        case .bonusMiles:
            return "Bonus Miles"
        }
    }
}

enum BenefitRecurrence: String, Codable, CaseIterable, Identifiable, Sendable {
    case monthly
    case quarterly
    case yearly
    case once

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monthly:
            return "Monthly"
        case .quarterly:
            return "Quarterly"
        case .yearly:
            return "Yearly"
        case .once:
            return "Once"
        }
    }
}
