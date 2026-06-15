import SwiftUI
import SwiftData

struct OfferEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let cards: [Card]

    private let offer: Offer?

    @State private var name: String
    @State private var issuer: String
    @State private var selectedCardIDs: Set<UUID>
    @State private var category: MerchantCategory?
    @State private var merchantNameContains: String
    @State private var minSpendText: String
    @State private var rewardType: OfferRewardType
    @State private var rewardValueText: String
    @State private var capText: String
    @State private var usageLimitText: String
    @State private var usedCount: Int
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var requiresEnrollment: Bool
    @State private var isEnrolled: Bool
    @State private var stackableWithBaseRewards: Bool
    @State private var notes: String
    @State private var errorMessage: String?

    init(cards: [Card], offer: Offer? = nil) {
        self.cards = cards
        self.offer = offer
        _name = State(initialValue: offer?.name ?? "")
        _issuer = State(initialValue: offer?.issuer ?? "")
        _selectedCardIDs = State(initialValue: Set(offer?.eligibleCardIds ?? []))
        _category = State(initialValue: offer?.category)
        _merchantNameContains = State(initialValue: offer?.merchantNameContains ?? "")
        _minSpendText = State(initialValue: offer?.minSpend.map { String($0) } ?? "")
        _rewardType = State(initialValue: offer?.rewardType ?? .statementCredit)
        _rewardValueText = State(initialValue: offer?.rewardValue.map { String($0) } ?? "")
        _capText = State(initialValue: offer?.cap.map { String($0) } ?? "")
        _usageLimitText = State(initialValue: offer?.usageLimit.map { String($0) } ?? "")
        _usedCount = State(initialValue: offer?.usedCount ?? 0)
        _startDate = State(initialValue: offer?.startDate ?? .now)
        _endDate = State(initialValue: offer?.endDate ?? .now)
        _requiresEnrollment = State(initialValue: offer?.requiresEnrollment ?? false)
        _isEnrolled = State(initialValue: offer?.isEnrolled ?? false)
        _stackableWithBaseRewards = State(initialValue: offer?.stackableWithBaseRewards ?? true)
        _notes = State(initialValue: offer?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Offer") {
                    TextField("Offer Name", text: $name)
                    TextField("Issuer", text: $issuer)

                    Picker("Category", selection: $category) {
                        Text("Any").tag(Optional<MerchantCategory>.none)
                        ForEach(MerchantCategory.allCases) { category in
                            Text(category.displayName).tag(Optional(category))
                        }
                    }

                    TextField("Merchant Name Contains (Optional)", text: $merchantNameContains)
                    TextField("Minimum Spend (Optional)", text: $minSpendText)
                        .keyboardType(.decimalPad)

                    Picker("Reward Type", selection: $rewardType) {
                        ForEach(OfferRewardType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }

                    TextField("Reward Value", text: $rewardValueText)
                        .keyboardType(.decimalPad)
                    TextField("Cap (Optional)", text: $capText)
                        .keyboardType(.decimalPad)
                    TextField("Usage Limit (Optional)", text: $usageLimitText)
                        .keyboardType(.numberPad)
                    Stepper("Used Count \(usedCount)", value: $usedCount, in: 0...999)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    Toggle("Requires Enrollment", isOn: $requiresEnrollment)
                    Toggle("Enrolled", isOn: $isEnrolled)
                    Toggle("Stack with Base Rewards", isOn: $stackableWithBaseRewards)
                    TextField("Notes (Optional)", text: $notes, axis: .vertical)
                }

                Section("Eligible Cards") {
                    if cards.isEmpty {
                        Text("Add cards first.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(cards) { card in
                            Toggle(
                                card.name,
                                isOn: Binding(
                                    get: { selectedCardIDs.contains(card.id) },
                                    set: { isSelected in
                                        if isSelected {
                                            selectedCardIDs.insert(card.id)
                                        } else {
                                            selectedCardIDs.remove(card.id)
                                        }
                                    }
                                )
                            )
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(offer == nil ? "New Offer" : "Edit Offer")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                }
            }
        }
    }

    private func save() {
        guard name.nilIfBlank != nil, issuer.nilIfBlank != nil else {
            errorMessage = "Offer name and issuer are required."
            return
        }

        guard selectedCardIDs.isEmpty == false else {
            errorMessage = "Select at least one eligible card."
            return
        }

        guard let rewardValue = Double(rewardValueText) else {
            errorMessage = "Enter a valid reward value."
            return
        }

        let minSpend = Double(minSpendText)
        let cap = Double(capText)
        let usageLimit = Int(usageLimitText)

        errorMessage = nil

        if let offer {
            offer.name = name
            offer.issuer = issuer
            offer.eligibleCardIds = Array(selectedCardIDs)
            offer.category = category
            offer.merchantNameContains = merchantNameContains.nilIfBlank
            offer.minSpend = minSpend
            offer.rewardType = rewardType
            offer.rewardValue = rewardValue
            offer.cap = cap
            offer.usageLimit = usageLimit
            offer.usedCount = usedCount
            offer.startDate = startDate
            offer.endDate = endDate
            offer.requiresEnrollment = requiresEnrollment
            offer.isEnrolled = isEnrolled
            offer.stackableWithBaseRewards = stackableWithBaseRewards
            offer.notes = notes.nilIfBlank
        } else {
            let newOffer = Offer(
                name: name,
                issuer: issuer,
                eligibleCardIds: Array(selectedCardIDs),
                category: category,
                merchantNameContains: merchantNameContains.nilIfBlank,
                minSpend: minSpend,
                rewardType: rewardType,
                rewardValue: rewardValue,
                cap: cap,
                usageLimit: usageLimit,
                usedCount: usedCount,
                startDate: startDate,
                endDate: endDate,
                requiresEnrollment: requiresEnrollment,
                isEnrolled: isEnrolled,
                stackableWithBaseRewards: stackableWithBaseRewards,
                notes: notes.nilIfBlank
            )
            modelContext.insert(newOffer)
        }

        try? modelContext.save()
        dismiss()
    }
}
