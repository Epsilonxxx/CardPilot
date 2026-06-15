import SwiftUI
import SwiftData

struct RewardRuleEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let card: Card
    private let rule: RewardRule?

    @State private var category: MerchantCategory
    @State private var paymentChannel: PaymentChannel?
    @State private var merchantNameContains: String
    @State private var rewardType: RewardType
    @State private var cashbackRateText: String
    @State private var pointMultiplierText: String
    @State private var pointProgram: String
    @State private var capText: String
    @State private var hasStartDate: Bool
    @State private var startDate: Date
    @State private var hasEndDate: Bool
    @State private var endDate: Date
    @State private var priority: Int
    @State private var errorMessage: String?

    init(card: Card, rule: RewardRule? = nil) {
        self.card = card
        self.rule = rule
        _category = State(initialValue: rule?.category ?? .general)
        _paymentChannel = State(initialValue: rule?.paymentChannel)
        _merchantNameContains = State(initialValue: rule?.merchantNameContains ?? "")
        _rewardType = State(initialValue: rule?.rewardType ?? .cashback)
        _cashbackRateText = State(initialValue: rule?.cashbackRate.map { String($0) } ?? "")
        _pointMultiplierText = State(initialValue: rule?.pointMultiplier.map { String($0) } ?? "")
        _pointProgram = State(initialValue: rule?.pointProgram ?? card.defaultPointProgram ?? "")
        _capText = State(initialValue: rule?.monthlyCap.map { String($0) } ?? "")
        _hasStartDate = State(initialValue: rule?.startDate != nil)
        _startDate = State(initialValue: rule?.startDate ?? .now)
        _hasEndDate = State(initialValue: rule?.endDate != nil)
        _endDate = State(initialValue: rule?.endDate ?? .now)
        _priority = State(initialValue: rule?.priority ?? 0)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Rule") {
                    Picker("Category", selection: $category) {
                        ForEach(MerchantCategory.allCases) { category in
                            Text(category.displayName).tag(category)
                        }
                    }

                    Picker("Payment Channel", selection: $paymentChannel) {
                        Text("Any").tag(Optional<PaymentChannel>.none)
                        ForEach(PaymentChannel.allCases) { channel in
                            Text(channel.displayName).tag(Optional(channel))
                        }
                    }

                    TextField("Merchant Name Contains (Optional)", text: $merchantNameContains)

                    Picker("Reward Type", selection: $rewardType) {
                        ForEach(RewardType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }

                    if rewardType == .cashback {
                        TextField("Cashback Rate (e.g. 0.03)", text: $cashbackRateText)
                            .keyboardType(.decimalPad)
                    } else {
                        TextField("Point Multiplier", text: $pointMultiplierText)
                            .keyboardType(.decimalPad)
                        TextField("Point Program (Optional)", text: $pointProgram)
                    }

                    TextField("Cap (Optional)", text: $capText)
                        .keyboardType(.decimalPad)

                    Stepper("Priority \(priority)", value: $priority, in: 0...100)
                }

                Section("Dates") {
                    Toggle("Has Start Date", isOn: $hasStartDate)
                    if hasStartDate {
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    }

                    Toggle("Has End Date", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(rule == nil ? "New Reward Rule" : "Edit Reward Rule")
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
        let cashbackRate = Double(cashbackRateText)
        let pointMultiplier = Double(pointMultiplierText)
        let cap = Double(capText)

        if rewardType == .cashback && cashbackRate == nil {
            errorMessage = "Enter a valid cashback rate."
            return
        }

        if rewardType != .cashback && pointMultiplier == nil {
            errorMessage = "Enter a valid point multiplier."
            return
        }

        errorMessage = nil

        if let rule {
            rule.category = category
            rule.paymentChannel = paymentChannel
            rule.merchantNameContains = merchantNameContains.nilIfBlank
            rule.rewardType = rewardType
            rule.cashbackRate = rewardType == .cashback ? cashbackRate : nil
            rule.pointMultiplier = rewardType == .cashback ? nil : pointMultiplier
            rule.pointProgram = rewardType == .cashback ? nil : pointProgram.nilIfBlank
            rule.monthlyCap = cap
            rule.totalCap = nil
            rule.startDate = hasStartDate ? startDate : nil
            rule.endDate = hasEndDate ? endDate : nil
            rule.priority = priority
        } else {
            let newRule = RewardRule(
                cardId: card.id,
                category: category,
                paymentChannel: paymentChannel,
                merchantNameContains: merchantNameContains.nilIfBlank,
                rewardType: rewardType,
                cashbackRate: rewardType == .cashback ? cashbackRate : nil,
                pointMultiplier: rewardType == .cashback ? nil : pointMultiplier,
                pointProgram: rewardType == .cashback ? nil : pointProgram.nilIfBlank,
                monthlyCap: cap,
                totalCap: nil,
                startDate: hasStartDate ? startDate : nil,
                endDate: hasEndDate ? endDate : nil,
                priority: priority
            )
            modelContext.insert(newRule)
        }

        try? modelContext.save()
        dismiss()
    }
}
