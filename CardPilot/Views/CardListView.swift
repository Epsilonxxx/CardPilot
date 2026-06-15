import SwiftUI
import SwiftData

struct CardListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Card.name) private var cards: [Card]
    @Query private var rewardRules: [RewardRule]
    @Query private var offers: [Offer]
    @Query private var benefits: [Benefit]

    @State private var editorSheet: CardEditorSheet?

    var body: some View {
        List {
            if cards.isEmpty {
                ContentUnavailableView(
                    "No Cards",
                    systemImage: "creditcard.trianglebadge.exclamationmark",
                    description: Text("Add a card to start comparing rewards.")
                )
            } else {
                ForEach(cards) { card in
                    NavigationLink {
                        CardDetailView(card: card)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(card.name)
                                    .font(.headline)
                                Spacer()
                                if card.isActive == false {
                                    Text("Disabled")
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                }
                            }

                            Text("\(card.issuer) - \(card.network.displayName)")
                                .foregroundStyle(.secondary)

                            if let lastFourDigits = card.lastFourDigits.nilIfBlank {
                                Text("Last 4: \(lastFourDigits)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            LabeledContent("Annual Fee", value: CurrencyFormatter.string(from: card.annualFee, currencyCode: "USD"))
                            LabeledContent("Fee Date", value: card.annualFeeDate.formatted(date: .abbreviated, time: .omitted))
                        }
                        .padding(.vertical, 4)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("Edit") {
                            editorSheet = .edit(card)
                        }
                        .tint(.blue)

                        Button("Delete", role: .destructive) {
                            delete(card)
                        }
                    }
                }
            }
        }
        .navigationTitle("My Cards")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorSheet = .create
                } label: {
                    Label("Add Card", systemImage: "plus")
                }
            }
        }
        .sheet(item: $editorSheet) { sheet in
            switch sheet {
            case .create:
                CardEditorView()
            case .edit(let card):
                CardEditorView(card: card)
            }
        }
    }

    private func delete(_ card: Card) {
        rewardRules
            .filter { $0.cardId == card.id }
            .forEach { modelContext.delete($0) }

        benefits
            .filter { $0.cardId == card.id }
            .forEach { modelContext.delete($0) }

        for offer in offers where offer.eligibleCardIds.contains(card.id) {
            offer.eligibleCardIds.removeAll { $0 == card.id }
            if offer.eligibleCardIds.isEmpty {
                modelContext.delete(offer)
            }
        }

        modelContext.delete(card)
        try? modelContext.save()
    }
}

private enum CardEditorSheet: Identifiable {
    case create
    case edit(Card)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let card):
            return card.id.uuidString
        }
    }
}
