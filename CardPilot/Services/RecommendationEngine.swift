import Foundation

struct RecommendationEngine {
    func recommend(
        for context: PurchaseContext,
        cards: [Card],
        rewardRules: [RewardRule],
        offers: [Offer],
        benefits: [Benefit],
        pointValuations: [PointValuation]
    ) -> [RecommendationResult] {
        let valuationLookup = Dictionary(
            uniqueKeysWithValues: pointValuations.map { ($0.programName.lowercased(), $0.valuePerPoint) }
        )

        return cards
            .filter(\.isActive)
            .map { card in
                buildResult(
                    for: card,
                    context: context,
                    rewardRules: rewardRules,
                    offers: offers,
                    benefits: benefits,
                    valuationLookup: valuationLookup
                )
            }
            .sorted { lhs, rhs in
                if lhs.estimatedValue == rhs.estimatedValue {
                    return lhs.card.name < rhs.card.name
                }
                return lhs.estimatedValue > rhs.estimatedValue
            }
    }

    private func buildResult(
        for card: Card,
        context: PurchaseContext,
        rewardRules: [RewardRule],
        offers: [Offer],
        benefits: [Benefit],
        valuationLookup: [String: Double]
    ) -> RecommendationResult {
        let matchingRules = rewardRules
            .filter { $0.cardId == card.id }
            .filter { matches(rule: $0, context: context) }

        let bestRule = matchingRules.max { lhs, rhs in
            let lhsValue = rewardValue(for: lhs, card: card, context: context, valuationLookup: valuationLookup)
            let rhsValue = rewardValue(for: rhs, card: card, context: context, valuationLookup: valuationLookup)

            if lhsValue == rhsValue {
                return lhs.priority < rhs.priority
            }
            return lhsValue < rhsValue
        }

        let rawBaseReward = bestRule.map {
            rewardValue(for: $0, card: card, context: context, valuationLookup: valuationLookup)
        } ?? 0

        let matchingOffers = offers
            .filter { matches(offer: $0, card: card, context: context) }

        let stackableOffers = matchingOffers.filter(\.stackableWithBaseRewards)
        let nonStackableOffer = matchingOffers
            .filter { !$0.stackableWithBaseRewards }
            .max { lhs, rhs in
                offerValue(for: lhs, card: card, context: context, valuationLookup: valuationLookup)
                    < offerValue(for: rhs, card: card, context: context, valuationLookup: valuationLookup)
            }

        let stackableOfferValue = stackableOffers.reduce(0) { partialResult, offer in
            partialResult + offerValue(for: offer, card: card, context: context, valuationLookup: valuationLookup)
        }

        let bestNonStackableValue = nonStackableOffer.map {
            offerValue(for: $0, card: card, context: context, valuationLookup: valuationLookup)
        } ?? 0

        // Non-stackable offers replace the base reward instead of double-counting it.
        let usesNonStackableOffer = bestNonStackableValue > rawBaseReward
        let appliedBaseReward = usesNonStackableOffer ? 0 : rawBaseReward
        let appliedNonStackableOffer = usesNonStackableOffer ? bestNonStackableValue : 0
        let appliedOfferValue = stackableOfferValue + appliedNonStackableOffer

        let benefitValue = estimatedBenefitValue(for: card, benefits: benefits, on: context.date)
        let annualFeeCost = card.annualFee / 365
        let estimatedValue = appliedBaseReward + appliedOfferValue + benefitValue - annualFeeCost
        let effectiveRate = context.amount > 0 ? estimatedValue / context.amount : 0
        let explanation = buildExplanation(
            card: card,
            context: context,
            bestRule: bestRule,
            rawBaseReward: rawBaseReward,
            stackableOffers: stackableOffers,
            nonStackableOffer: nonStackableOffer,
            usesNonStackableOffer: usesNonStackableOffer,
            stackableOfferValue: stackableOfferValue,
            benefitValue: benefitValue,
            annualFeeCost: annualFeeCost,
            valuationLookup: valuationLookup
        )

        return RecommendationResult(
            card: card,
            estimatedValue: estimatedValue,
            effectiveRate: effectiveRate,
            baseRewardValue: appliedBaseReward,
            offerValue: appliedOfferValue,
            benefitValue: benefitValue,
            annualFeeCost: annualFeeCost,
            totalCost: annualFeeCost,
            explanation: explanation
        )
    }

    private func matches(rule: RewardRule, context: PurchaseContext) -> Bool {
        guard categoryMatches(rule.category, purchaseCategory: context.category) else {
            return false
        }

        if let paymentChannel = rule.paymentChannel, paymentChannel != context.paymentChannel {
            return false
        }

        if let merchantNameContains = rule.merchantNameContains,
           merchantMatches(merchantNameContains, merchantName: context.merchantName) == false {
            return false
        }

        return dateInRange(context.date, startDate: rule.startDate, endDate: rule.endDate)
    }

    private func matches(offer: Offer, card: Card, context: PurchaseContext) -> Bool {
        guard offer.eligibleCardIds.contains(card.id) else {
            return false
        }

        guard dateInRange(context.date, startDate: offer.startDate, endDate: offer.endDate) else {
            return false
        }

        if offer.requiresEnrollment && offer.isEnrolled == false {
            return false
        }

        if let minSpend = offer.minSpend, context.amount < minSpend {
            return false
        }

        if let usageLimit = offer.usageLimit, offer.usedCount >= usageLimit {
            return false
        }

        if let category = offer.category, category != context.category {
            return false
        }

        if let merchantNameContains = offer.merchantNameContains,
           merchantMatches(merchantNameContains, merchantName: context.merchantName) == false {
            return false
        }

        return true
    }

    private func rewardValue(
        for rule: RewardRule,
        card: Card,
        context: PurchaseContext,
        valuationLookup: [String: Double]
    ) -> Double {
        let rawValue: Double

        switch rule.rewardType {
        case .cashback:
            rawValue = context.amount * (rule.cashbackRate ?? 0)
        case .points, .miles:
            let multiplier = rule.pointMultiplier ?? 0
            let programName = rule.pointProgram ?? card.defaultPointProgram
            let pointValue = pointValue(for: programName, valuationLookup: valuationLookup)
            rawValue = context.amount * multiplier * pointValue
        }

        return applyCaps(rawValue, caps: [rule.monthlyCap, rule.totalCap])
    }

    private func offerValue(
        for offer: Offer,
        card: Card,
        context: PurchaseContext,
        valuationLookup: [String: Double]
    ) -> Double {
        let rawValue: Double

        switch offer.rewardType {
        case .statementCredit:
            rawValue = offer.rewardValue
        case .cashback:
            rawValue = offer.rewardValue <= 1 ? context.amount * offer.rewardValue : offer.rewardValue
        case .bonusPoints, .bonusMiles:
            let pointValue = pointValue(for: card.defaultPointProgram, valuationLookup: valuationLookup)
            rawValue = context.amount * offer.rewardValue * pointValue
        }

        return applyCaps(rawValue, caps: [offer.cap])
    }

    private func estimatedBenefitValue(for card: Card, benefits: [Benefit], on date: Date) -> Double {
        benefits
            .filter { $0.cardId == card.id }
            .filter { benefit in
                guard let expirationDate = benefit.expirationDate else {
                    return true
                }
                return expirationDate >= date
            }
            .reduce(0) { partialResult, benefit in
                let remainingValue = max(0, benefit.userEstimatedValue - benefit.usedValue)
                return partialResult + (remainingValue / max(1, recurrenceDays(for: benefit.recurrence)))
            }
    }

    private func buildExplanation(
        card: Card,
        context: PurchaseContext,
        bestRule: RewardRule?,
        rawBaseReward: Double,
        stackableOffers: [Offer],
        nonStackableOffer: Offer?,
        usesNonStackableOffer: Bool,
        stackableOfferValue: Double,
        benefitValue: Double,
        annualFeeCost: Double,
        valuationLookup: [String: Double]
    ) -> [String] {
        var lines: [String] = []

        if let bestRule {
            switch bestRule.rewardType {
            case .cashback:
                let percentage = (bestRule.cashbackRate ?? 0) * 100
                lines.append("Base reward: \(card.name) earns \(trimmed(percentage))% cashback for this purchase, worth \(money(rawBaseReward, currency: context.currency)).")
            case .points, .miles:
                let multiplier = bestRule.pointMultiplier ?? 0
                let programName = bestRule.pointProgram ?? card.defaultPointProgram ?? "the default program"
                let unitValue = pointValue(for: bestRule.pointProgram ?? card.defaultPointProgram, valuationLookup: valuationLookup)
                lines.append("Base reward: \(card.name) earns \(trimmed(multiplier))x \(bestRule.rewardType.rawValue) in \(programName), valued at \(money(rawBaseReward, currency: context.currency)) using \(trimmed(unitValue)) per point.")
            }
        } else {
            lines.append("Base reward: no matching reward rule, so the purchase earns no modeled base reward.")
        }

        if stackableOffers.isEmpty == false {
            let names = stackableOffers.map(\.name).joined(separator: ", ")
            lines.append("Offers: stackable offer(s) \(names) add \(money(stackableOfferValue, currency: context.currency)).")
        }

        if let nonStackableOffer {
            let value = offerValue(for: nonStackableOffer, card: card, context: context, valuationLookup: valuationLookup)
            if usesNonStackableOffer {
                lines.append("Offers: non-stackable offer \(nonStackableOffer.name) replaces the base reward and contributes \(money(value, currency: context.currency)).")
            } else {
                lines.append("Offers: non-stackable offer \(nonStackableOffer.name) is weaker than the base reward and is ignored.")
            }
        }

        if benefitValue > 0 {
            lines.append("Benefits: unused card benefits contribute an amortized \(money(benefitValue, currency: context.currency)) for this decision.")
        }

        if annualFeeCost > 0 {
            lines.append("Costs: the annual fee is amortized at \(money(annualFeeCost, currency: context.currency)) per day.")
        } else {
            lines.append("Costs: no annual fee deduction applies.")
        }

        return lines
    }

    private func categoryMatches(_ ruleCategory: MerchantCategory, purchaseCategory: MerchantCategory) -> Bool {
        if ruleCategory == .general {
            return true
        }
        return ruleCategory == purchaseCategory
    }

    private func merchantMatches(_ needle: String, merchantName: String?) -> Bool {
        guard let merchantName else {
            return false
        }

        return merchantName.localizedCaseInsensitiveContains(needle)
    }

    private func pointValue(for programName: String?, valuationLookup: [String: Double]) -> Double {
        guard let programName else {
            return 0
        }
        return valuationLookup[programName.lowercased()] ?? 0
    }

    private func applyCaps(_ value: Double, caps: [Double?]) -> Double {
        caps.compactMap { $0 }.reduce(value) { partialResult, cap in
            min(partialResult, cap)
        }
    }

    private func recurrenceDays(for recurrence: BenefitRecurrence) -> Double {
        switch recurrence {
        case .monthly:
            return 30
        case .quarterly:
            return 91
        case .yearly:
            return 365
        case .once:
            return 365
        }
    }

    private func dateInRange(_ date: Date, startDate: Date?, endDate: Date?) -> Bool {
        if let startDate, date < startDate {
            return false
        }
        if let endDate, date > endDate {
            return false
        }
        return true
    }

    private func money(_ value: Double, currency: String) -> String {
        String(format: "%@%.2f", currency == "USD" ? "$" : "\(currency) ", value)
    }

    private func trimmed(_ value: Double) -> String {
        if value.rounded() == value {
            return String(Int(value))
        }
        return String(format: "%.2f", value)
    }
}
