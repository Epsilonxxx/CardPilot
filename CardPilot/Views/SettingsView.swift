import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query(sort: \PointValuation.programName) private var pointValuations: [PointValuation]

    @State private var editorSheet: PointValuationEditorSheet?

    var body: some View {
        List {
            Section("Point Valuations") {
                if pointValuations.isEmpty {
                    Text("No point valuations configured.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(pointValuations) { valuation in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(valuation.programName)
                                    .font(.headline)
                                Text("Value per point")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(CurrencyFormatter.string(from: valuation.valuePerPoint, currencyCode: "USD"))
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editorSheet = .edit(valuation)
                        }
                    }
                }

                Button {
                    editorSheet = .create
                } label: {
                    Label("Add Point Valuation", systemImage: "plus")
                }
            }

            Section("Privacy") {
                Text("\u{672C} App \u{4E0D}\u{4FDD}\u{5B58}\u{5B8C}\u{6574}\u{5361}\u{53F7}\u{FF0C}\u{4E0D}\u{63A5}\u{5165}\u{94F6}\u{884C}\u{8D26}\u{6237}\u{FF0C}\u{4E0D}\u{540C}\u{6B65}\u{4EA4}\u{6613}\u{6570}\u{636E}\u{3002}")
            }

            Section("Data") {
                Button("Export Data (Coming Soon)") {}
                    .disabled(true)
            }
        }
        .navigationTitle("Settings")
        .sheet(item: $editorSheet) { sheet in
            switch sheet {
            case .create:
                PointValuationEditorView()
            case .edit(let valuation):
                PointValuationEditorView(pointValuation: valuation)
            }
        }
    }
}

private enum PointValuationEditorSheet: Identifiable {
    case create
    case edit(PointValuation)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let valuation):
            return valuation.id.uuidString
        }
    }
}
