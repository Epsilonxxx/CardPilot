import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab: AppTab = .bestCard
    @State private var didSeedSampleData = false
    @State private var seedErrorMessage: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                BestCardCalculatorView()
            }
            .tabItem {
                Label(AppTab.bestCard.title, systemImage: AppTab.bestCard.systemImage)
            }
            .tag(AppTab.bestCard)

            NavigationStack {
                CardListView()
            }
            .tabItem {
                Label(AppTab.cards.title, systemImage: AppTab.cards.systemImage)
            }
            .tag(AppTab.cards)

            NavigationStack {
                OfferListView()
            }
            .tabItem {
                Label(AppTab.offers.title, systemImage: AppTab.offers.systemImage)
            }
            .tag(AppTab.offers)

            NavigationStack {
                AnnualFeeDashboardView()
            }
            .tabItem {
                Label(AppTab.annualFee.title, systemImage: AppTab.annualFee.systemImage)
            }
            .tag(AppTab.annualFee)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label(AppTab.settings.title, systemImage: AppTab.settings.systemImage)
            }
            .tag(AppTab.settings)
        }
        .task {
            guard didSeedSampleData == false else {
                return
            }

            didSeedSampleData = true

            do {
                try SampleDataSeeder().seedIfNeeded(modelContext: modelContext)
            } catch {
                seedErrorMessage = error.localizedDescription
            }
        }
        .alert("Unable to Seed Sample Data", isPresented: Binding(
            get: { seedErrorMessage != nil },
            set: { newValue in
                if newValue == false {
                    seedErrorMessage = nil
                }
            }
        )) {
            Button("OK", role: .cancel) {
                seedErrorMessage = nil
            }
        } message: {
            Text(seedErrorMessage ?? "Unknown error.")
        }
    }
}

#Preview {
    ContentView()
}
