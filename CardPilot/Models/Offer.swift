import Foundation
import SwiftData

@Model
final class Offer {
    var id: UUID
    var name: String
    var issuer: String
    var eligibleCardIds: [UUID]
    var category: MerchantCategory?
    var merchantNameContains: String?
    var minSpend: Double?
    var rewardType: OfferRewardType
    var rewardValue: Double
    var cap: Double?
    var usageLimit: Int?
    var usedCount: Int
    var startDate: Date
    var endDate: Date
    var requiresEnrollment: Bool
    var isEnrolled: Bool
    var stackableWithBaseRewards: Bool
    var notes: String?

    init(
        id: UUID = UUID(),
        name: String,
        issuer: String,
        eligibleCardIds: [UUID],
        category: MerchantCategory? = nil,
        merchantNameContains: String? = nil,
        minSpend: Double? = nil,
        rewardType: OfferRewardType,
        rewardValue: Double,
        cap: Double? = nil,
        usageLimit: Int? = nil,
        usedCount: Int = 0,
        startDate: Date,
        endDate: Date,
        requiresEnrollment: Bool = false,
        isEnrolled: Bool = false,
        stackableWithBaseRewards: Bool = true,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.issuer = issuer
        self.eligibleCardIds = eligibleCardIds
        self.category = category
        self.merchantNameContains = merchantNameContains
        self.minSpend = minSpend
        self.rewardType = rewardType
        self.rewardValue = rewardValue
        self.cap = cap
        self.usageLimit = usageLimit
        self.usedCount = usedCount
        self.startDate = startDate
        self.endDate = endDate
        self.requiresEnrollment = requiresEnrollment
        self.isEnrolled = isEnrolled
        self.stackableWithBaseRewards = stackableWithBaseRewards
        self.notes = notes
    }
}
