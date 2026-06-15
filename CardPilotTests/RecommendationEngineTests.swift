import XCTest
@testable import CardPilot

final class RecommendationEngineTests: XCTestCase {
    private let engine = RecommendationEngine()

    func testCashbackCardWinsWhenCashValueIsHigher() {
        var data = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 100,
            merchantName: "Fresh Grocer",
            category: .grocery,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )

        XCTAssertEqual(results.first?.card.name, "CashBack Everyday")
        XCTAssertEqual(results.first?.baseRewardValue ?? 0, 3, accuracy: 0.0001)
    }

    func testOfferCanPushACardToFirstPlace() {
        var data = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 100,
            merchantName: "Downtown Bistro",
            category: .dining,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )

        XCTAssertEqual(results.first?.card.name, "Dining Rewards Gold")
        XCTAssertEqual(results.first?.offerValue ?? 0, 20, accuracy: 0.0001)
    }

    func testExpiredOfferIsIgnored() {
        let data = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 100,
            merchantName: "Downtown Bistro",
            category: .dining,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        data.offers.first?.endDate = Date.daysFromNow(-1)

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )

        let target = try XCTUnwrap(results.first { $0.card.name == "Dining Rewards Gold" })
        XCTAssertEqual(target.offerValue, 0, accuracy: 0.0001)
    }

    func testUnenrolledOfferIsIgnoredWhenEnrollmentIsRequired() {
        let data = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 100,
            merchantName: "Downtown Bistro",
            category: .dining,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        let offer = try! XCTUnwrap(data.offers.first)
        offer.requiresEnrollment = true
        offer.isEnrolled = false

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )

        let target = try XCTUnwrap(results.first { $0.card.name == "Dining Rewards Gold" })
        XCTAssertEqual(target.offerValue, 0, accuracy: 0.0001)
    }

    func testAnnualFeeCostIsDeducted() {
        let data = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 200,
            merchantName: "Air Ticket Hub",
            category: .travel,
            paymentChannel: .online,
            date: .now,
            currency: "USD"
        )

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: [],
            benefits: [],
            pointValuations: data.pointValuations
        )

        let travelCardResult = try XCTUnwrap(results.first { $0.card.name == "Travel Premier" })
        XCTAssertEqual(travelCardResult.annualFeeCost, 550 / 365, accuracy: 0.0001)
        XCTAssertEqual(
            travelCardResult.estimatedValue,
            travelCardResult.baseRewardValue - travelCardResult.annualFeeCost,
            accuracy: 0.0001
        )
    }

    func testPointValuationChangesRanking() {
        let baselineData = SampleData.make(referenceDate: .now)
        let context = PurchaseContext(
            amount: 100,
            merchantName: "Fresh Grocer",
            category: .grocery,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        let baselineResults = engine.recommend(
            for: context,
            cards: baselineData.cards,
            rewardRules: baselineData.rewardRules,
            offers: baselineData.offers,
            benefits: baselineData.benefits,
            pointValuations: baselineData.pointValuations
        )
        XCTAssertEqual(baselineResults.first?.card.name, "CashBack Everyday")

        let higherValuationData = SampleData.make(referenceDate: .now)
        higherValuationData.pointValuations
            .first { $0.programName == "Example Rewards" }?
            .valuePerPoint = 0.02

        let repricedResults = engine.recommend(
            for: context,
            cards: higherValuationData.cards,
            rewardRules: higherValuationData.rewardRules,
            offers: higherValuationData.offers,
            benefits: higherValuationData.benefits,
            pointValuations: higherValuationData.pointValuations
        )

        XCTAssertEqual(repricedResults.first?.card.name, "Dining Rewards Gold")
    }

    func testNonStackableOfferDoesNotDoubleCountBaseReward() {
        let data = SampleData.make(referenceDate: .now)
        let card = try! XCTUnwrap(data.cards.first { $0.name == "CashBack Everyday" })
        data.offers.append(
            Offer(
                name: "General Spend 10 Credit",
                issuer: "Example Bank",
                eligibleCardIds: [card.id],
                category: .general,
                rewardType: .statementCredit,
                rewardValue: 10,
                startDate: Date.daysFromNow(-1),
                endDate: Date.daysFromNow(30),
                requiresEnrollment: false,
                isEnrolled: false,
                stackableWithBaseRewards: false
            )
        )

        let context = PurchaseContext(
            amount: 100,
            merchantName: "Corner Store",
            category: .general,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )

        let results = engine.recommend(
            for: context,
            cards: data.cards,
            rewardRules: data.rewardRules,
            offers: data.offers,
            benefits: data.benefits,
            pointValuations: data.pointValuations
        )

        let result = try XCTUnwrap(results.first { $0.card.id == card.id })
        XCTAssertEqual(result.baseRewardValue, 0, accuracy: 0.0001)
        XCTAssertEqual(result.offerValue, 10, accuracy: 0.0001)
        XCTAssertEqual(result.estimatedValue, 10, accuracy: 0.0001)
    }
}
