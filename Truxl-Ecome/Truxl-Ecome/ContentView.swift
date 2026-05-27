import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var store = AppStore()

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            CartView()
                .tabItem {
                    Label("Cart", systemImage: "cart.fill")
                }
                .badge(store.cartCount)

            OrdersView()
                .tabItem {
                    Label("Orders", systemImage: "shippingbox.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .environmentObject(store)
        .onAppear {
            store.configure(modelContext: modelContext)
        }
        .sheet(isPresented: $store.isAuthPresented) {
            AuthView()
                .environmentObject(store)
                .presentationDetents([.medium, .large])
        }
        .alert("Action failed", isPresented: Binding(get: { store.cartErrorMessage != nil }, set: { _ in store.cartErrorMessage = nil })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(store.cartErrorMessage ?? "")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [CartItemRecord.self, FavoriteRecord.self, UserSessionRecord.self, OrderRecord.self], inMemory: true)
}
