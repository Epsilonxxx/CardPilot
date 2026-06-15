import SwiftUI
import SwiftData

struct OfferListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Offer.endDate, order: .forward) private var offers: [Offer]
    @Query(sort: \Card.name) private var cards: [Card]

    @State private var showCurrentOnly = false
    @State private var showEnrollmentOnly = false
    @State private var showExpiringSoonOnly = false
    @State private var editorSheet: OfferEditorSheet?

    private var filteredOffers: [Offer] {
        offers.filter { offer in
            let now = Date()
            let isCurrent = offer.startDate <= now && offer.endDate >= now
            let needsEnrollment = offer.requiresEnrollment
            let cutoffDate = Calendar.current.date(byAdding: .day, value: 14, to: now) ?? now
            let expiringSoon = offer.endDate >= now && offer.endDate <= cutoffDate

            if showCurrentOnly && isCurrent == false {
                return false
            }
            if showEnrollmentOnly && needsEnrollment == false {
                return false
            }
            if showExpiringSoonOnly && expiringSoon == false {
                return false
            }
            return true
        }
    }

    var body: some View {
        List {
            Section("Filters") {
                Toggle("Current Active", isOn: $showCurrentOnly)
                Toggle("Needs Enrollment", isOn: $showEnrollmentOnly)
                Toggle("Expiring Soon", isOn: $showExpiringSoonOnly)
            }

            Section("Offers") {
                if filteredOffers.isEmpty {
                    ContentUnavailableView(
                        "No Offers",
                        systemImage: "tag.slash",
                        description: Text("Add an offer or relax the filters.")
                    )
                } else {
                    ForEach(filteredOffers) { offer in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(offer.name)
                                .font(.headline)
                            Text("\(offer.issuer) - \(offer.rewardType.displayName)")
                                .foregroundStyle(.secondary)
                            Text(eligibleCardNames(for: offer))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("\(offer.startDate.formatted(date: .abbreviated, time: .omitted)) - \(offer.endDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Edit") {
                                editorSheet = .edit(offer)
                            }
                            .tint(.blue)

                            Button("Delete", role: .destructive) {
                                modelContext.delete(offer)
                                try? modelContext.save()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Offers")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorSheet = .create
                } label: {
                    Label("Add Offer", systemImage: "plus")
                }
            }
        }
        .sheet(item: $editorSheet) { sheet in
            switch sheet {
            case .create:
                OfferEditorView(cards: cards)
            case .edit(let offer):
                OfferEditorView(cards: cards, offer: offer)
            }
        }
    }

    private func eligibleCardNames(for offer: Offer) -> String {
        let names = cards
            .filter { offer.eligibleCardIds.contains($0.id) }
            .map(\.name)
        return names.isEmpty ? "No cards selected" : names.joined(separator: ", ")
    }
}

private enum OfferEditorSheet: Identifiable {
    case create
    case edit(Offer)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let offer):
            return offer.id.uuidString
        }
    }
}
