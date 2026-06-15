import SwiftUI
import SwiftData

struct CardEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let card: Card?

    @State private var name: String
    @State private var issuer: String
    @State private var network: CardNetwork
    @State private var lastFourDigits: String
    @State private var annualFeeText: String
    @State private var annualFeeDate: Date
    @State private var defaultPointProgram: String
    @State private var notes: String
    @State private var isActive: Bool
    @State private var errorMessage: String?

    init(card: Card? = nil) {
        self.card = card
        _name = State(initialValue: card?.name ?? "")
        _issuer = State(initialValue: card?.issuer ?? "")
        _network = State(initialValue: card?.network ?? .visa)
        _lastFourDigits = State(initialValue: card?.lastFourDigits ?? "")
        _annualFeeText = State(initialValue: card.map { String(format: "%.2f", $0.annualFee) } ?? "0")
        _annualFeeDate = State(initialValue: card?.annualFeeDate ?? .now)
        _defaultPointProgram = State(initialValue: card?.defaultPointProgram ?? "")
        _notes = State(initialValue: card?.notes ?? "")
        _isActive = State(initialValue: card?.isActive ?? true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Card") {
                    TextField("Card Name", text: $name)
                    TextField("Issuer", text: $issuer)

                    Picker("Network", selection: $network) {
                        ForEach(CardNetwork.allCases) { network in
                            Text(network.displayName).tag(network)
                        }
                    }

                    TextField("Last Four Digits (Optional)", text: $lastFourDigits)
                        .keyboardType(.numberPad)
                    TextField("Annual Fee", text: $annualFeeText)
                        .keyboardType(.decimalPad)
                    DatePicker("Annual Fee Date", selection: $annualFeeDate, displayedComponents: .date)
                    TextField("Default Point Program (Optional)", text: $defaultPointProgram)
                    TextField("Notes (Optional)", text: $notes, axis: .vertical)
                    Toggle("Active", isOn: $isActive)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(card == nil ? "New Card" : "Edit Card")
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
            errorMessage = "Card name and issuer are required."
            return
        }

        guard let annualFee = Double(annualFeeText) else {
            errorMessage = "Enter a valid annual fee."
            return
        }

        errorMessage = nil

        if let card {
            card.name = name
            card.issuer = issuer
            card.network = network
            card.lastFourDigits = lastFourDigits.nilIfBlank
            card.annualFee = annualFee
            card.annualFeeDate = annualFeeDate
            card.defaultPointProgram = defaultPointProgram.nilIfBlank
            card.notes = notes.nilIfBlank
            card.isActive = isActive
        } else {
            let newCard = Card(
                name: name,
                issuer: issuer,
                network: network,
                lastFourDigits: lastFourDigits.nilIfBlank,
                annualFee: annualFee,
                annualFeeDate: annualFeeDate,
                defaultPointProgram: defaultPointProgram.nilIfBlank,
                notes: notes.nilIfBlank,
                isActive: isActive
            )
            modelContext.insert(newCard)
        }

        try? modelContext.save()
        dismiss()
    }
}
