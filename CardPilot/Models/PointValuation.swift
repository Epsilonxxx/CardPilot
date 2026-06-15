import Foundation
import SwiftData

@Model
final class PointValuation {
    var id: UUID
    var programName: String
    var valuePerPoint: Double

    init(
        id: UUID = UUID(),
        programName: String,
        valuePerPoint: Double
    ) {
        self.id = id
        self.programName = programName
        self.valuePerPoint = valuePerPoint
    }
}
