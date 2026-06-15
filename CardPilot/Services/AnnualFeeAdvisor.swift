import Foundation

struct AnnualFeeSnapshot: Identifiable {
    let card: Card
    let usedBenefitValue: Double
    let remainingBenefitValue: Double
    let netValue: Double
    let suggestion: String
    let nextAnnualFeeDate: Date

    var id: UUID { card.id }
}

struct AnnualFeeAdvisor {
    func snapshot(for card: Card, benefits: [Benefit], asOf date: Date = .now) -> AnnualFeeSnapshot {
        let cardBenefits = benefits.filter { $0.cardId == card.id }
        let usedBenefitValue = cardBenefits.reduce(0) { $0 + $1.usedValue }
        let remainingBenefitValue = cardBenefits.reduce(0) { partialResult, benefit in
            guard benefit.expirationDate.map({ $0 >= date }) ?? true else {
                return partialResult
            }

            let remaining = max(0, benefit.userEstimatedValue - benefit.usedValue)
            return partialResult + remaining
        }

        let netValue = usedBenefitValue + remainingBenefitValue - card.annualFee
        let suggestion: String
        if netValue >= 0 {
            suggestion = "\u{4FDD}\u{7559}"
        } else if netValue >= -(card.annualFee * 0.25) {
            suggestion = "\u{590D}\u{67E5}"
        } else {
            suggestion = "\u{8003}\u{8651}\u{9500}\u{5361}"
        }

        return AnnualFeeSnapshot(
            card: card,
            usedBenefitValue: usedBenefitValue,
            remainingBenefitValue: remainingBenefitValue,
            netValue: netValue,
            suggestion: suggestion,
            nextAnnualFeeDate: card.annualFeeDate
        )
    }
}
