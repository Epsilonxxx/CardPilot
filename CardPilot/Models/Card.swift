import Foundation
import SwiftData

@Model
final class Card {
    var id: UUID
    var name: String
    var issuer: String
    var network: CardNetwork
    var lastFourDigits: String?
    var annualFee: Double
    var annualFeeDate: Date
    var defaultPointProgram: String?
    var notes: String?
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        issuer: String,
        network: CardNetwork,
        lastFourDigits: String? = nil,
        annualFee: Double,
        annualFeeDate: Date,
        defaultPointProgram: String? = nil,
        notes: String? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.issuer = issuer
        self.network = network
        self.lastFourDigits = lastFourDigits
        self.annualFee = annualFee
        self.annualFeeDate = annualFeeDate
        self.defaultPointProgram = defaultPointProgram
        self.notes = notes
        self.isActive = isActive
    }
}
