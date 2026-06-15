import Foundation

struct SampleDataBundle {
    var cards: [Card]
    var rewardRules: [RewardRule]
    var offers: [Offer]
    var benefits: [Benefit]
    var pointValuations: [PointValuation]
}

enum SampleData {
    static func make(referenceDate: Date = .now, calendar: Calendar = .current) -> SampleDataBundle {
        let cashBackEveryday = Card(
            name: "CashBack Everyday",
            issuer: "Example Bank",
            network: .visa,
            annualFee: 0,
            annualFeeDate: referenceDate,
            isActive: true
        )

        let diningRewardsGold = Card(
            name: "Dining Rewards Gold",
            issuer: "Example Bank",
            network: .amex,
            annualFee: 250,
            annualFeeDate: referenceDate,
            defaultPointProgram: "Example Rewards",
            isActive: true
        )

        let travelPremier = Card(
            name: "Travel Premier",
            issuer: "Example Bank",
            network: .visa,
            annualFee: 550,
            annualFeeDate: referenceDate,
            defaultPointProgram: "Travel Points",
            isActive: true
        )

        let activeStartDate = calendar.date(byAdding: .day, value: -30, to: referenceDate) ?? referenceDate
        let activeEndDate = calendar.date(byAdding: .day, value: 30, to: referenceDate) ?? referenceDate

        let rewardRules = [
            RewardRule(
                cardId: cashBackEveryday.id,
                category: .general,
                rewardType: .cashback,
                cashbackRate: 0.01,
                priority: 1
            ),
            RewardRule(
                cardId: cashBackEveryday.id,
                category: .grocery,
                rewardType: .cashback,
                cashbackRate: 0.03,
                priority: 10
            ),
            RewardRule(
                cardId: diningRewardsGold.id,
                category: .dining,
                rewardType: .points,
                pointMultiplier: 4,
                pointProgram: "Example Rewards",
                priority: 10
            ),
            RewardRule(
                cardId: diningRewardsGold.id,
                category: .grocery,
                rewardType: .points,
                pointMultiplier: 3,
                pointProgram: "Example Rewards",
                priority: 9
            ),
            RewardRule(
                cardId: travelPremier.id,
                category: .travel,
                rewardType: .points,
                pointMultiplier: 3,
                pointProgram: "Travel Points",
                priority: 10
            ),
            RewardRule(
                cardId: travelPremier.id,
                category: .general,
                rewardType: .points,
                pointMultiplier: 1,
                pointProgram: "Travel Points",
                priority: 1
            )
        ]

        let offers = [
            Offer(
                name: "Dining Spend 100 Get 20",
                issuer: "Example Bank",
                eligibleCardIds: [diningRewardsGold.id],
                category: .dining,
                minSpend: 100,
                rewardType: .statementCredit,
                rewardValue: 20,
                usageLimit: 1,
                usedCount: 0,
                startDate: activeStartDate,
                endDate: activeEndDate,
                requiresEnrollment: false,
                isEnrolled: false,
                stackableWithBaseRewards: true
            ),
            Offer(
                name: "Hotel 5x Accelerator",
                issuer: "Example Bank",
                eligibleCardIds: [travelPremier.id],
                category: .hotel,
                rewardType: .bonusPoints,
                rewardValue: 5,
                cap: 100,
                startDate: activeStartDate,
                endDate: activeEndDate,
                requiresEnrollment: false,
                isEnrolled: false,
                stackableWithBaseRewards: true
            )
        ]

        let pointValuations = [
            PointValuation(programName: "Example Rewards", valuePerPoint: 0.01),
            PointValuation(programName: "Travel Points", valuePerPoint: 0.015)
        ]

        return SampleDataBundle(
            cards: [cashBackEveryday, diningRewardsGold, travelPremier],
            rewardRules: rewardRules,
            offers: offers,
            benefits: [],
            pointValuations: pointValuations
        )
    }
}
