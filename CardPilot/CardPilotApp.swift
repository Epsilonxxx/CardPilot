import SwiftUI
import SwiftData

@main
struct CardPilotApp: App {
    private var sharedModelContainer: ModelContainer = {
        do {
            return try ModelContainer(
                for: Card.self,
                RewardRule.self,
                Offer.self,
                Benefit.self,
                PointValuation.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
