import Foundation

struct RecommendationResult: Identifiable {
    var id: UUID { card.id }
    let card: Card
    let estimatedValue: Double
    let effectiveRate: Double
    let baseRewardValue: Double
    let offerValue: Double
    let benefitValue: Double
    let annualFeeCost: Double
    let totalCost: Double
    let explanation: [String]
}
