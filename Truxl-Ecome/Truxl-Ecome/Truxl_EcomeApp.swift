import SwiftUI
import SwiftData

@main
struct Truxl_EcomeApp: App {
    init() {
        TruxlAnalytics.configure()
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            CartItemRecord.self,
            FavoriteRecord.self,
            UserSessionRecord.self,
            OrderRecord.self
        ])
        let modelConfiguration = ModelConfiguration(
            "TruxlEcommerceStore",
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            let fallbackConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            do {
                return try ModelContainer(for: schema, configurations: [fallbackConfiguration])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
