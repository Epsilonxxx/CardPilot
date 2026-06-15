import SwiftUI
import SwiftData

struct AnnualFeeDashboardView: View {
    @Query(sort: \Card.annualFeeDate, order: .forward) private var cards: [Card]
    @Query private var benefits: [Benefit]

    private let advisor = AnnualFeeAdvisor()

    private var snapshots: [AnnualFeeSnapshot] {
        cards
            .map { advisor.snapshot(for: $0, benefits: benefits) }
            .sorted { $0.nextAnnualFeeDate < $1.nextAnnualFeeDate }
    }

    var body: some View {
        List {
            if snapshots.isEmpty {
                ContentUnavailableView(
                    "No Cards Yet",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("Add cards to review annual fee value.")
                )
            } else {
                ForEach(snapshots) { snapshot in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(snapshot.card.name)
                                .font(.headline)
                            Spacer()
                            Text(snapshot.suggestion)
                                .font(.subheadline)
                                .foregroundStyle(suggestionColor(snapshot.suggestion))
                        }

                        LabeledContent("Next Fee Date", value: snapshot.nextAnnualFeeDate.formatted(date: .abbreviated, time: .omitted))
                        LabeledContent("Annual Fee", value: CurrencyFormatter.string(from: snapshot.card.annualFee, currencyCode: "USD"))
                        LabeledContent("Used Benefit Value", value: CurrencyFormatter.string(from: snapshot.usedBenefitValue, currencyCode: "USD"))
                        LabeledContent("Remaining Benefit Value", value: CurrencyFormatter.string(from: snapshot.remainingBenefitValue, currencyCode: "USD"))
                        LabeledContent("Net Value", value: CurrencyFormatter.string(from: snapshot.netValue, currencyCode: "USD"))
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Annual Fees")
    }

    private func suggestionColor(_ suggestion: String) -> Color {
        switch suggestion {
        case "\u{4FDD}\u{7559}":
            return .green
        case "\u{590D}\u{67E5}":
            return .orange
        default:
            return .red
        }
    }
}
