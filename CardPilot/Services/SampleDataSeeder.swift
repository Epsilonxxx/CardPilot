import Foundation
import SwiftData

@MainActor
struct SampleDataSeeder {
    func seedIfNeeded(modelContext: ModelContext) throws {
        let existingCards = try modelContext.fetchCount(FetchDescriptor<Card>())
        guard existingCards == 0 else {
            return
        }

        let sample = SampleData.make(referenceDate: .now)

        sample.cards.forEach { modelContext.insert($0) }
        sample.rewardRules.forEach { modelContext.insert($0) }
        sample.offers.forEach { modelContext.insert($0) }
        sample.benefits.forEach { modelContext.insert($0) }
        sample.pointValuations.forEach { modelContext.insert($0) }

        try modelContext.save()
    }
}
