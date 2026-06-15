import Foundation
import Observation

@Observable
final class RecommendationListViewModel {
    var context: PurchaseContext
    var recommendations: [RecommendationResult] = []

    private let engine = RecommendationEngine()
    private let data: SampleDataBundle

    init(
        data: SampleDataBundle = SampleData.make(),
        context: PurchaseContext = .preview
    ) {
        self.data = data
        self.context = context
        refresh()
    }

    func refresh() {
        recommendations = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )
    }
}
