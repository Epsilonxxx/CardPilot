import Foundation
import SwiftData

@Model
final class RewardRule {
    var id: UUID
    var cardId: UUID
    var category: MerchantCategory
    var paymentChannel: PaymentChannel?
    var merchantNameContains: String?
    var rewardType: RewardType
    var cashbackRate: Double?
    var pointMultiplier: Double?
    var pointProgram: String?
    var monthlyCap: Double?
    var totalCap: Double?
    var startDate: Date?
    var endDate: Date?
    var priority: Int

    init(
        id: UUID = UUID(),
        cardId: UUID,
        category: MerchantCategory,
        paymentChannel: PaymentChannel? = nil,
        merchantNameContains: String? = nil,
        rewardType: RewardType,
        cashbackRate: Double? = nil,
        pointMultiplier: Double? = nil,
        pointProgram: String? = nil,
        monthlyCap: Double? = nil,
        totalCap: Double? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil,
        priority: Int = 0
    ) {
        self.id = id
        self.cardId = cardId
        self.category = category
        self.paymentChannel = paymentChannel
        self.merchantNameContains = merchantNameContains
        self.rewardType = rewardType
        self.cashbackRate = cashbackRate
        self.pointMultiplier = pointMultiplier
        self.pointProgram = pointProgram
        self.monthlyCap = monthlyCap
        self.totalCap = totalCap
        self.startDate = startDate
        self.endDate = endDate
        self.priority = priority
    }
}
