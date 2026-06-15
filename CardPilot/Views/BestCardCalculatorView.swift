import SwiftUI
import SwiftData

struct BestCardCalculatorView: View {
    @Query(sort: \Card.name) private var cards: [Card]
    @Query private var rewardRules: [RewardRule]
    @Query(sort: \Offer.endDate, order: .forward) private var offers: [Offer]
    @Query private var benefits: [Benefit]
    @Query(sort: \PointValuation.programName) private var pointValuations: [PointValuation]

    @State private var viewModel = BestCardCalculatorViewModel()

    var body: some View {
        List {
            Section("Purchase") {
                TextField("Amount", text: $viewModel.amountText)
                    .keyboardType(.decimalPad)

                TextField("Merchant Name (Optional)", text: $viewModel.merchantName)

                Picker("Category", selection: $viewModel.selectedCategory) {
                    ForEach(MerchantCategory.allCases) { category in
                        Text(category.displayName).tag(category)
                    }
                }

                Picker("Payment Method", selection: $viewModel.selectedPaymentChannel) {
                    ForEach(PaymentChannel.allCases) { channel in
                        Text(channel.displayName).tag(channel)
                    }
                }

                Button("Calculate") {
                    viewModel.calculate(
                        cards: cards,
                        rewardRules: rewardRules,
                        offers: offers,
                        benefits: benefits,
                        pointValuations: pointValuations
                    )
                }
                .buttonStyle(.borderedProminent)
                .disabled(cards.isEmpty)
            }

            if let validationMessage = viewModel.validationMessage {
                Section {
                    Text(validationMessage)
                        .foregroundStyle(.red)
                }
            }

            if let bestResult = viewModel.results.first {
                Section("Best Recommendation") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(bestResult.card.name)
                                    .font(.headline)
                                Text(bestResult.card.issuer)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(CurrencyFormatter.string(from: bestResult.estimatedValue, currencyCode: "USD"))
                                .font(.title3)
                                .fontWeight(.semibold)
                        }

                        LabeledContent("Base Reward", value: CurrencyFormatter.string(from: bestResult.baseRewardValue, currencyCode: "USD"))
                        LabeledContent("Offer Value", value: CurrencyFormatter.string(from: bestResult.offerValue, currencyCode: "USD"))
                        LabeledContent("Benefit Value", value: CurrencyFormatter.string(from: bestResult.benefitValue, currencyCode: "USD"))
                        LabeledContent("Annual Fee Cost", value: CurrencyFormatter.string(from: bestResult.annualFeeCost, currencyCode: "USD"))
                        LabeledContent("Total Expected Value", value: CurrencyFormatter.string(from: bestResult.estimatedValue, currencyCode: "USD"))
                        LabeledContent("Effective Rate", value: PercentageFormatter.string(from: bestResult.effectiveRate))
                    }
                }

                Section("Recommendation Reasons") {
                    ForEach(bestResult.explanation, id: \.self) { line in
                        Text(line)
                    }
                }
            }

            if viewModel.results.isEmpty == false {
                Section("Alternatives") {
                    ForEach(Array(viewModel.results.enumerated()), id: \.element.id) { index, result in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("\(index + 1). \(result.card.name)")
                                    .font(.headline)
                                Spacer()
                                Text(CurrencyFormatter.string(from: result.estimatedValue, currencyCode: "USD"))
                            }

                            Text("Rate \(PercentageFormatter.string(from: result.effectiveRate))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            } else if cards.isEmpty == false {
                Section {
                    ContentUnavailableView(
                        "No Recommendation Yet",
                        systemImage: "wand.and.stars",
                        description: Text("Enter purchase details and tap calculate.")
                    )
                }
            }
        }
        .navigationTitle("Best Card")
        .onAppear {
            if viewModel.amountText.isEmpty {
                viewModel.amountText = "100"
            }
        }
    }
}
