import Foundation
import SwiftData

@Model
final class Benefit {
    var id: UUID
    var cardId: UUID
    var name: String
    var faceValue: Double
    var userEstimatedValue: Double
    var usedValue: Double
    var expirationDate: Date?
    var recurrence: BenefitRecurrence
    var notes: String?

    init(
        id: UUID = UUID(),
        cardId: UUID,
        name: String,
        faceValue: Double,
        userEstimatedValue: Double,
        usedValue: Double = 0,
        expirationDate: Date? = nil,
        recurrence: BenefitRecurrence,
        notes: String? = nil
    ) {
        self.id = id
        self.cardId = cardId
        self.name = name
        self.faceValue = faceValue
        self.userEstimatedValue = userEstimatedValue
        self.usedValue = usedValue
        self.expirationDate = expirationDate
        self.recurrence = recurrence
        self.notes = notes
    }
}
