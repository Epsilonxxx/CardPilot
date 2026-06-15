import Foundation
import Observation

@Observable
final class BestCardCalculatorViewModel {
    var amountText: String = ""
    var merchantName: String = ""
    var selectedCategory: MerchantCategory = .general
    var selectedPaymentChannel: PaymentChannel = .physicalCard
    var results: [RecommendationResult] = []
    var validationMessage: String?

    private let engine = RecommendationEngine()

    func calculate(
        cards: [Card],
        rewardRules: [RewardRule],
        offers: [Offer],
        benefits: [Benefit],
        pointValuations: [PointValuation]
    ) {
        guard let amount = Double(amountText), amount > 0 else {
            results = []
            validationMessage = "Enter a valid amount greater than zero."
            return
        }

        validationMessage = nil

        let context = PurchaseContext(
            amount: amount,
            merchantName: merchantName.nilIfBlank,
            category: selectedCategory,
            paymentChannel: selectedPaymentChannel,
            date: .now,
            currency: "USD"
        )

        results = engine.recommend(
            for: context,
            cards: cards,
            rewardRules: rewardRules,
            offers: offers,
            benefits: benefits,
            pointValuations: pointValuations
        )
    }
}
