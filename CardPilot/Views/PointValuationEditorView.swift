import SwiftUI
import SwiftData

struct PointValuationEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let pointValuation: PointValuation?

    @State private var programName: String
    @State private var valuePerPointText: String
    @State private var errorMessage: String?

    init(pointValuation: PointValuation? = nil) {
        self.pointValuation = pointValuation
        _programName = State(initialValue: pointValuation?.programName ?? "")
        _valuePerPointText = State(initialValue: pointValuation?.valuePerPoint.map { String($0) } ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Point Valuation") {
                    TextField("Program Name", text: $programName)
                    TextField("Value Per Point", text: $valuePerPointText)
                        .keyboardType(.decimalPad)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(pointValuation == nil ? "New Valuation" : "Edit Valuation")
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
        guard let programName = programName.nilIfBlank else {
            errorMessage = "Program name is required."
            return
        }

        guard let valuePerPoint = Double(valuePerPointText) else {
            errorMessage = "Enter a valid value."
            return
        }

        errorMessage = nil

        if let pointValuation {
            pointValuation.programName = programName
            pointValuation.valuePerPoint = valuePerPoint
        } else {
            modelContext.insert(
                PointValuation(
                    programName: programName,
                    valuePerPoint: valuePerPoint
                )
            )
        }

        try? modelContext.save()
        dismiss()
    }
}
