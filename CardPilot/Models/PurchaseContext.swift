import Foundation

struct PurchaseContext: Sendable {
    var amount: Double
    var merchantName: String?
    var category: MerchantCategory
    var paymentChannel: PaymentChannel
    var date: Date
    var currency: String
}

extension PurchaseContext {
    static var preview: PurchaseContext {
        PurchaseContext(
            amount: 120,
            merchantName: "Neighborhood Market",
            category: .grocery,
            paymentChannel: .physicalCard,
            date: .now,
            currency: "USD"
        )
    }
}
