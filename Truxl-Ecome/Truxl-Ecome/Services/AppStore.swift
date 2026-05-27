import Foundation
import SwiftData

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var cartItems: [CartLine] = []
    @Published private(set) var favoriteProductIDs: Set<String> = []
    @Published private(set) var orders: [OrderRecord] = []
    @Published private(set) var mobileNumber: String?
    @Published var isAuthPresented = false
    @Published var pendingProduct: Product?
    @Published var cartErrorMessage: String?

    private var modelContext: ModelContext?
    private let authService = AuthService()

    var isLoggedIn: Bool { mobileNumber != nil }
    var cartCount: Int { cartItems.reduce(0) { $0 + $1.quantity } }
    var cartSubtotal: Decimal { cartItems.reduce(0) { $0 + $1.lineTotal } }
    var deliveryFee: Decimal { cartItems.isEmpty ? 0 : 99 }
    var cartTotal: Decimal { cartSubtotal + deliveryFee }

    func configure(modelContext: ModelContext) {
        guard self.modelContext == nil else { return }
        self.modelContext = modelContext
        refreshState()
    }

    func requestAddToCart(_ product: Product, quantity: Int = 1) {
        guard isLoggedIn else {
            pendingProduct = product
            isAuthPresented = true
            return
        }

        addToCart(product, quantity: quantity)
    }

    func validateMobile(_ mobile: String) throws {
        try authService.validateMobile(mobile)
    }

    func verifyOTPAndLogin(mobile: String, otp: String) throws {
        try authService.verifyOTP(otp)
        login(mobileNumber: mobile)

        if let pendingProduct {
            addToCart(pendingProduct)
            self.pendingProduct = nil
        }
    }

    func logout() {
        guard let modelContext else { return }
        do {
            let sessions = try modelContext.fetch(FetchDescriptor<UserSessionRecord>())
            sessions.forEach { modelContext.delete($0) }
            try modelContext.save()
            mobileNumber = nil
        } catch {
            cartErrorMessage = "Logout failed. Please try again."
        }
    }

    func addToCart(_ product: Product, quantity: Int = 1) {
        guard let modelContext else { return }
        do {
            let records = try modelContext.fetch(FetchDescriptor<CartItemRecord>())
            if let existing = records.first(where: { $0.productID == product.id }) {
                existing.quantity += quantity
            } else {
                modelContext.insert(CartItemRecord(productID: product.id, quantity: quantity))
            }
            try modelContext.save()
            refreshCart()
        } catch {
            cartErrorMessage = "Could not add item to cart."
        }
    }

    func updateQuantity(for product: Product, quantity: Int) {
        guard let modelContext else { return }
        do {
            let records = try modelContext.fetch(FetchDescriptor<CartItemRecord>())
            guard let record = records.first(where: { $0.productID == product.id }) else { return }
            if quantity <= 0 {
                modelContext.delete(record)
            } else {
                record.quantity = quantity
            }
            try modelContext.save()
            refreshCart()
        } catch {
            cartErrorMessage = "Could not update cart item."
        }
    }

    func removeFromCart(_ product: Product) {
        updateQuantity(for: product, quantity: 0)
    }

    func toggleFavorite(_ product: Product) {
        guard let modelContext else { return }
        do {
            let records = try modelContext.fetch(FetchDescriptor<FavoriteRecord>())
            if let existing = records.first(where: { $0.productID == product.id }) {
                modelContext.delete(existing)
            } else {
                modelContext.insert(FavoriteRecord(productID: product.id))
            }
            try modelContext.save()
            refreshFavorites()
        } catch {
            cartErrorMessage = "Could not update wishlist."
        }
    }

    func checkout() {
        guard let modelContext, !cartItems.isEmpty else { return }
        do {
            modelContext.insert(OrderRecord(total: cartTotal, itemCount: cartCount))
            let records = try modelContext.fetch(FetchDescriptor<CartItemRecord>())
            records.forEach { modelContext.delete($0) }
            try modelContext.save()
            refreshState()
        } catch {
            cartErrorMessage = "Checkout failed. Please try again."
        }
    }

    private func login(mobileNumber: String) {
        guard let modelContext else { return }
        do {
            let sessions = try modelContext.fetch(FetchDescriptor<UserSessionRecord>())
            sessions.forEach { modelContext.delete($0) }
            modelContext.insert(UserSessionRecord(mobileNumber: mobileNumber))
            try modelContext.save()
            self.mobileNumber = mobileNumber
            isAuthPresented = false
        } catch {
            cartErrorMessage = "Login failed. Please try again."
        }
    }

    private func refreshState() {
        refreshSession()
        refreshCart()
        refreshFavorites()
        refreshOrders()
    }

    private func refreshSession() {
        guard let modelContext else { return }
        mobileNumber = try? modelContext.fetch(FetchDescriptor<UserSessionRecord>()).first?.mobileNumber
    }

    private func refreshCart() {
        guard let modelContext else { return }
        let productsByID = Dictionary(uniqueKeysWithValues: SampleProducts.all.map { ($0.id, $0) })
        let records = (try? modelContext.fetch(FetchDescriptor<CartItemRecord>())) ?? []
        cartItems = records.compactMap { record in
            guard let product = productsByID[record.productID] else { return nil }
            return CartLine(product: product, quantity: max(1, record.quantity))
        }
        .sorted { $0.product.name < $1.product.name }
    }

    private func refreshFavorites() {
        guard let modelContext else { return }
        let records = (try? modelContext.fetch(FetchDescriptor<FavoriteRecord>())) ?? []
        favoriteProductIDs = Set(records.map(\.productID))
    }

    private func refreshOrders() {
        guard let modelContext else { return }
        let records = (try? modelContext.fetch(FetchDescriptor<OrderRecord>())) ?? []
        orders = records.sorted { $0.createdAt > $1.createdAt }
    }
}
