import SwiftUI
import SwiftData

struct CardDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var rewardRules: [RewardRule]
    @Query private var offers: [Offer]
    @Query private var benefits: [Benefit]

    let card: Card

    @State private var sheet: CardDetailSheet?

    private var cardRewardRules: [RewardRule] {
        rewardRules
            .filter { $0.cardId == card.id }
            .sorted { $0.priority > $1.priority }
    }

    private var cardOffers: [Offer] {
        offers
            .filter { $0.eligibleCardIds.contains(card.id) }
            .sorted { $0.endDate < $1.endDate }
    }

    private var cardBenefits: [Benefit] {
        benefits.filter { $0.cardId == card.id }
    }

    private var annualFeeSnapshot: AnnualFeeSnapshot {
        AnnualFeeAdvisor().snapshot(for: card, benefits: cardBenefits)
    }

    var body: some View {
        List {
            Section("Card Info") {
                LabeledContent("Name", value: card.name)
                LabeledContent("Issuer", value: card.issuer)
                LabeledContent("Network", value: card.network.displayName)
                LabeledContent("Last 4", value: card.lastFourDigits.nilIfBlank ?? "Not set")
                LabeledContent("Annual Fee", value: CurrencyFormatter.string(from: card.annualFee, currencyCode: "USD"))
                LabeledContent("Annual Fee Date", value: card.annualFeeDate.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Point Program", value: card.defaultPointProgram.nilIfBlank ?? "Not set")
                LabeledContent("Notes", value: card.notes.nilIfBlank ?? "None")
                LabeledContent("Status", value: card.isActive ? "Active" : "Inactive")
            }

            Section("Reward Rules") {
                if cardRewardRules.isEmpty {
                    Text("No reward rules yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cardRewardRules) { rule in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(rule.category.displayName)
                                .font(.headline)
                            Text(ruleDescription(rule))
                                .foregroundStyle(.secondary)
                            Text("Priority \(rule.priority)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Edit") {
                                sheet = .editRule(rule)
                            }
                            .tint(.blue)

                            Button("Delete", role: .destructive) {
                                modelContext.delete(rule)
                                try? modelContext.save()
                            }
                        }
                    }
                }
            }

            Section("Offers") {
                if cardOffers.isEmpty {
                    Text("No offers for this card.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cardOffers) { offer in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(offer.name)
                                .font(.headline)
                            Text("\(offer.rewardType.displayName) - \(offer.startDate.formatted(date: .abbreviated, time: .omitted)) to \(offer.endDate.formatted(date: .abbreviated, time: .omitted))")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("Benefits") {
                if cardBenefits.isEmpty {
                    Text("No benefits tracked yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cardBenefits) { benefit in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(benefit.name)
                                .font(.headline)
                            Text("Used \(CurrencyFormatter.string(from: benefit.usedValue, currencyCode: "USD")) of \(CurrencyFormatter.string(from: benefit.userEstimatedValue, currencyCode: "USD"))")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("Annual Fee") {
                LabeledContent("Used Benefit Value", value: CurrencyFormatter.string(from: annualFeeSnapshot.usedBenefitValue, currencyCode: "USD"))
                LabeledContent("Remaining Benefit Value", value: CurrencyFormatter.string(from: annualFeeSnapshot.remainingBenefitValue, currencyCode: "USD"))
                LabeledContent("Net Value", value: CurrencyFormatter.string(from: annualFeeSnapshot.netValue, currencyCode: "USD"))
                LabeledContent("Suggestion", value: annualFeeSnapshot.suggestion)
            }
        }
        .navigationTitle(card.name)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Edit Card") {
                    sheet = .editCard
                }

                Button {
                    sheet = .addRule
                } label: {
                    Label("Add Rule", systemImage: "plus")
                }
            }
        }
        .sheet(item: $sheet) { destination in
            switch destination {
            case .editCard:
                CardEditorView(card: card)
            case .addRule:
                RewardRuleEditorView(card: card)
            case .editRule(let rule):
                RewardRuleEditorView(card: card, rule: rule)
            }
        }
    }

    private func ruleDescription(_ rule: RewardRule) -> String {
        switch rule.rewardType {
        case .cashback:
            let rate = (rule.cashbackRate ?? 0) * 100
            return "\(rule.paymentChannel?.displayName ?? "Any channel"), \(String(format: "%.2f", rate))% cashback"
        case .points, .miles:
            return "\(rule.paymentChannel?.displayName ?? "Any channel"), \(rule.pointMultiplier ?? 0, specifier: "%.1f")x \(rule.rewardType.displayName)"
        }
    }
}

private enum CardDetailSheet: Identifiable {
    case editCard
    case addRule
    case editRule(RewardRule)

    var id: String {
        switch self {
        case .editCard:
            return "editCard"
        case .addRule:
            return "addRule"
        case .editRule(let rule):
            return rule.id.uuidString
        }
    }
}
