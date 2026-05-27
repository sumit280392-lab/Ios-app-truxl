import Foundation
import SwiftUI
import SwiftData
import UserNotifications
import Combine
#if canImport(TruxlSDK)
import TruxlSDK
#endif

enum ProductCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case fashion = "Fashion"
    case tech = "Tech"
    case home = "Home"
    case beauty = "Beauty"

    var id: String { rawValue }
}

struct Product: Identifiable, Hashable {
    let id: String
    let name: String
    let shortDescription: String
    let fullDescription: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let category: ProductCategory
    let imageNames: [String]
    let accentColor: Color

    var priceText: String { price.formatted(.currency(code: "INR").precision(.fractionLength(0))) }
    var originalPriceText: String? { originalPrice?.formatted(.currency(code: "INR").precision(.fractionLength(0))) }

    static func == (lhs: Product, rhs: Product) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum ProductSort: String, CaseIterable, Identifiable {
    case recommended = "Recommended"
    case priceLowHigh = "Price: Low to High"
    case priceHighLow = "Price: High to Low"
    case rating = "Top Rated"

    var id: String { rawValue }
}

enum SampleProducts {
    static let all: [Product] = [
        Product(id: "air-pods-max", name: "AuraMax Headphones", shortDescription: "Wireless over-ear audio with active noise cancellation.", fullDescription: "Premium aluminum headphones tuned for deep bass, clear vocals, and long listening sessions. Includes active noise cancellation, transparency mode, and a soft knit canopy for all-day comfort.", price: 24999, originalPrice: 29999, rating: 4.8, reviewCount: 842, category: .tech, imageNames: ["headphones", "waveform", "hifispeaker.2"], accentColor: .indigo),
        Product(id: "minimal-sneakers", name: "Luxe Knit Sneakers", shortDescription: "Breathable everyday sneakers with cushioned soles.", fullDescription: "A lightweight knit upper, sculpted midsole, and soft heel collar make these sneakers ideal for everyday wear without sacrificing a refined look.", price: 6499, originalPrice: 7999, rating: 4.6, reviewCount: 319, category: .fashion, imageNames: ["shoeprints.fill", "figure.walk", "sparkles"], accentColor: .teal),
        Product(id: "smart-watch-pro", name: "PulseFit Watch Pro", shortDescription: "Fitness tracking, calls, and health metrics in one watch.", fullDescription: "Track workouts, monitor heart trends, receive calls, and stay on top of your day with a bright always-on display and multi-day battery life.", price: 11999, originalPrice: 14999, rating: 4.7, reviewCount: 587, category: .tech, imageNames: ["applewatch", "heart.fill", "figure.run"], accentColor: .pink),
        Product(id: "ceramic-lamp", name: "Ceramic Glow Lamp", shortDescription: "Warm ambient lighting for bedrooms and lounges.", fullDescription: "A hand-finished ceramic base paired with a linen shade creates a warm, soft glow for nightstands, living rooms, and reading corners.", price: 3499, originalPrice: nil, rating: 4.5, reviewCount: 126, category: .home, imageNames: ["lamp.table.fill", "lightbulb.fill", "house.fill"], accentColor: .orange),
        Product(id: "leather-tote", name: "Structured Leather Tote", shortDescription: "Premium tote with laptop sleeve and magnetic closure.", fullDescription: "Crafted from smooth vegan leather with a structured silhouette, padded laptop compartment, internal pockets, and a secure magnetic closure.", price: 8999, originalPrice: 10999, rating: 4.9, reviewCount: 274, category: .fashion, imageNames: ["bag.fill", "laptopcomputer", "tag.fill"], accentColor: .brown),
        Product(id: "skin-serum", name: "Hydra Silk Serum", shortDescription: "Lightweight daily serum for hydrated, brighter skin.", fullDescription: "A fast-absorbing serum formulated with hyaluronic acid and niacinamide to support smoother texture and a fresh morning glow.", price: 1799, originalPrice: 2199, rating: 4.4, reviewCount: 198, category: .beauty, imageNames: ["drop.fill", "sparkle", "leaf.fill"], accentColor: .mint)
    ]
}

@Model
final class CartItemRecord {
    @Attribute(.unique) var productID: String
    var quantity: Int
    var addedAt: Date

    init(productID: String, quantity: Int = 1, addedAt: Date = .now) {
        self.productID = productID
        self.quantity = quantity
        self.addedAt = addedAt
    }
}

@Model
final class FavoriteRecord {
    @Attribute(.unique) var productID: String
    var createdAt: Date

    init(productID: String, createdAt: Date = .now) {
        self.productID = productID
        self.createdAt = createdAt
    }
}

@Model
final class UserSessionRecord {
    @Attribute(.unique) var mobileNumber: String
    var loggedInAt: Date

    init(mobileNumber: String, loggedInAt: Date = .now) {
        self.mobileNumber = mobileNumber
        self.loggedInAt = loggedInAt
    }
}

@Model
final class OrderRecord {
    var orderID: String
    var createdAt: Date
    var total: Double
    var itemCount: Int

    init(orderID: String = UUID().uuidString, createdAt: Date = .now, total: Double, itemCount: Int) {
        self.orderID = orderID
        self.createdAt = createdAt
        self.total = total
        self.itemCount = itemCount
    }
}

struct CartLine: Identifiable {
    let product: Product
    var quantity: Int

    var id: String { product.id }
    var lineTotal: Double { product.price * Double(quantity) }
}

enum AuthError: LocalizedError {
    case invalidMobile
    case invalidOTP

    var errorDescription: String? {
        switch self {
        case .invalidMobile:
            return "Enter the sample mobile number 9990803600."
        case .invalidOTP:
            return "Incorrect OTP. Use 1234 for demo login."
        }
    }
}

struct AuthService {
    static let validMobileNumber = "9990803600"
    static let validOTP = "1234"

    func validateMobile(_ mobileNumber: String) throws {
        guard mobileNumber == Self.validMobileNumber else { throw AuthError.invalidMobile }
    }

    func verifyOTP(_ otp: String) throws {
        guard otp == Self.validOTP else { throw AuthError.invalidOTP }
    }
}

protocol ProductRepositoryProtocol {
    func fetchProducts() async throws -> [Product]
}

struct ProductRepository: ProductRepositoryProtocol {
    func fetchProducts() async throws -> [Product] {
        try await Task.sleep(for: .milliseconds(350))
        return SampleProducts.all
    }
}

struct NotificationService {
    func requestAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            // Push notifications are optional in the demo build.
        }
    }
}

enum TruxlAnalytics {
    static let projectToken = "trxl_proj_demo_123"
    static let clientSecret = "demo-secret-key-256bit-0123456789abcdef"
    static let endpoint = "https://ingestion.api.stage.truxl.com"

    static func configure() {
        #if canImport(TruxlSDK)
        Truxl.initialize(
            config: TruxlConfig.Builder(
                projectToken: projectToken,
                clientSecret: clientSecret
            )
            .apiEndpoint(endpoint)
            .batchSize(20)
            .flushIntervalMs(5000)
            .build()
        )
        #endif
    }

    static func identify(mobileNumber: String) {
        #if canImport(TruxlSDK)
        Truxl.identify("mobile-\(mobileNumber)", traits: ["mobile_number": mobileNumber])
        #endif
    }

    static func trackAddToCart(product: Product, quantity: Int) {
        #if canImport(TruxlSDK)
        Truxl.track("add_to_cart", properties: [
            "product_id": product.id,
            "product_name": product.name,
            "category": product.category.rawValue,
            "price": product.price,
            "quantity": quantity
        ])
        #endif
    }

    static func trackCheckout(total: Double, itemCount: Int) {
        #if canImport(TruxlSDK)
        Truxl.track("checkout", properties: [
            "total": total,
            "item_count": itemCount
        ])
        #endif
    }

    static func sendAppTestEvent() async -> String {
        #if canImport(TruxlSDK)
        let testID = UUID().uuidString
        configure()
        Truxl.track("app_test_event", properties: [
            "test_id": testID,
            "source": "profile_debug_button",
            "timestamp_ms": Int(Date().timeIntervalSince1970 * 1000)
        ])
        Truxl.flush()
        try? await Task.sleep(for: .seconds(8))

        let queuedEvents = UserDefaults.standard.string(forKey: "truxl_event_queue") ?? "[]"
        if queuedEvents.contains(testID) {
            return "Event queued for retry. Check network or endpoint status."
        }
        return "Test event flushed successfully."
        #else
        return "TruxlSDK is not linked to this app target."
        #endif
    }
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var products: [Product] = SampleProducts.all
    @Published var searchText = ""
    @Published var selectedCategory: ProductCategory = .all
    @Published var sort: ProductSort = .recommended
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository: ProductRepositoryProtocol

    init(repository: ProductRepositoryProtocol = ProductRepository()) {
        self.repository = repository
    }

    var filteredProducts: [Product] {
        var result = products
        if selectedCategory != .all {
            result = result.filter { $0.category == selectedCategory }
        }
        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let query = searchText.localizedLowercase
            result = result.filter { $0.name.localizedLowercase.contains(query) || $0.shortDescription.localizedLowercase.contains(query) }
        }
        switch sort {
        case .recommended:
            return result
        case .priceLowHigh:
            return result.sorted { $0.price < $1.price }
        case .priceHighLow:
            return result.sorted { $0.price > $1.price }
        case .rating:
            return result.sorted { $0.rating > $1.rating }
        }
    }

    func loadProducts() async {
        guard products.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        do {
            products = try await repository.fetchProducts()
        } catch {
            errorMessage = "Unable to load products. Please try again."
        }
        isLoading = false
    }
}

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
    var cartSubtotal: Double { cartItems.reduce(0) { $0 + $1.lineTotal } }
    var deliveryFee: Double { cartItems.isEmpty ? 0 : 99 }
    var cartTotal: Double { cartSubtotal + deliveryFee }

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
            TruxlAnalytics.trackAddToCart(product: product, quantity: quantity)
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
            let checkoutTotal = cartTotal
            let checkoutItemCount = cartCount
            modelContext.insert(OrderRecord(total: checkoutTotal, itemCount: checkoutItemCount))
            let records = try modelContext.fetch(FetchDescriptor<CartItemRecord>())
            records.forEach { modelContext.delete($0) }
            try modelContext.save()
            TruxlAnalytics.trackCheckout(total: checkoutTotal, itemCount: checkoutItemCount)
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
            TruxlAnalytics.identify(mobileNumber: mobileNumber)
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

struct PrimaryButton: View {
    let title: String
    let systemImage: String?
    var tint: Color = .black
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(tint)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct ProductImageView: View {
    let product: Product
    let imageName: String
    var height: CGFloat = 160

    var body: some View {
        ZStack {
            LinearGradient(colors: [product.accentColor.opacity(0.25), Color(.systemGray6)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: imageName)
                .font(.system(size: height * 0.34, weight: .semibold))
                .foregroundStyle(product.accentColor)
                .symbolRenderingMode(.hierarchical)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct RatingView: View {
    let rating: Double
    let reviewCount: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill").foregroundStyle(.yellow)
            Text(String(format: "%.1f", rating)).fontWeight(.semibold)
            Text("(\(reviewCount))").foregroundStyle(.secondary)
        }
        .font(.footnote)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, minHeight: 260)
    }
}

struct QuantityStepper: View {
    let quantity: Int
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button { onChange(max(1, quantity - 1)) } label: { Image(systemName: "minus").frame(width: 34, height: 34) }
                .disabled(quantity <= 1)
            Text("\(quantity)").font(.headline.monospacedDigit()).frame(minWidth: 24)
            Button { onChange(quantity + 1) } label: { Image(systemName: "plus").frame(width: 34, height: 34) }
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}

struct ProductCardView: View {
    let product: Product
    let isFavorite: Bool
    let onOpen: () -> Void
    let onFavorite: () -> Void
    let onAddToCart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Button(action: onOpen) {
                    ProductImageView(product: product, imageName: product.imageNames.first ?? "shippingbox.fill", height: 132)
                }
                .buttonStyle(.plain)

                Button(action: onFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isFavorite ? .red : .primary)
                        .frame(width: 34, height: 34)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
            }

            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(product.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .frame(minHeight: 36, alignment: .topLeading)
                    Text(product.shortDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .frame(minHeight: 34, alignment: .topLeading)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(product.priceText)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        if let original = product.originalPriceText {
                            Text(original)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .strikethrough()
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                    }
                }
            }
            .buttonStyle(.plain)

            Button(action: onAddToCart) {
                Label("Add", systemImage: "cart.badge.plus")
                    .font(.caption.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(Color.black)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 8)
    }
}

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedProduct: Product?

    private let columns = [GridItem(.adaptive(minimum: 156), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    categoryFilters
                    sortPicker

                    if viewModel.isLoading {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 260)
                    } else if viewModel.filteredProducts.isEmpty {
                        EmptyStateView(title: "No products found", message: "Try a different search, category, or sort option.", systemImage: "magnifyingglass")
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(viewModel.filteredProducts) { product in
                                ProductCardView(product: product, isFavorite: store.favoriteProductIDs.contains(product.id), onOpen: { selectedProduct = product }, onFavorite: { store.toggleFavorite(product) }, onAddToCart: { store.requestAddToCart(product) })
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Truxl")
            .navigationDestination(item: $selectedProduct) { product in
                ProductDetailView(product: product)
            }
            .searchable(text: $viewModel.searchText, prompt: "Search premium picks")
            .task { await viewModel.loadProducts() }
            .alert("Something went wrong", isPresented: Binding(get: { viewModel.errorMessage != nil }, set: { _ in viewModel.errorMessage = nil })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Curated for you").font(.largeTitle.weight(.bold))
            Text("Premium essentials across style, tech, home, and beauty.").font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ProductCategory.allCases) { category in
                    Button {
                        withAnimation(.snappy) { viewModel.selectedCategory = category }
                    } label: {
                        Text(category.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(viewModel.selectedCategory == category ? Color.black : Color(.systemBackground))
                            .foregroundStyle(viewModel.selectedCategory == category ? .white : .primary)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sortPicker: some View {
        Menu {
            Picker("Sort", selection: $viewModel.sort) {
                ForEach(ProductSort.allCases) { sort in
                    Text(sort.rawValue).tag(sort)
                }
            }
        } label: {
            Label(viewModel.sort.rawValue, systemImage: "arrow.up.arrow.down")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
        }
    }
}

struct ProductDetailView: View {
    @EnvironmentObject private var store: AppStore
    let product: Product
    @State private var selectedImageIndex = 0
    @State private var quantity = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                TabView(selection: $selectedImageIndex) {
                    ForEach(Array(product.imageNames.enumerated()), id: \.offset) { index, imageName in
                        ProductImageView(product: product, imageName: imageName, height: 310)
                            .padding(.horizontal, 18)
                            .tag(index)
                    }
                }
                .frame(height: 330)
                .tabViewStyle(.page(indexDisplayMode: .automatic))

                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(product.name).font(.title.bold())
                            RatingView(rating: product.rating, reviewCount: product.reviewCount)
                        }
                        Spacer()
                        Button { store.toggleFavorite(product) } label: {
                            Image(systemName: store.favoriteProductIDs.contains(product.id) ? "heart.fill" : "heart")
                                .foregroundStyle(store.favoriteProductIDs.contains(product.id) ? .red : .primary)
                                .frame(width: 42, height: 42)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                        }
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(product.priceText).font(.title3.bold())
                        if let original = product.originalPriceText {
                            Text(original).font(.subheadline).foregroundStyle(.secondary).strikethrough()
                        }
                    }

                    Text(product.fullDescription).font(.body).foregroundStyle(.secondary).lineSpacing(3)

                    HStack {
                        Text("Quantity").font(.headline)
                        Spacer()
                        QuantityStepper(quantity: quantity) { quantity = $0 }
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        PrimaryButton(title: "Add to Cart", systemImage: "cart.badge.plus") { store.requestAddToCart(product, quantity: quantity) }
                        PrimaryButton(title: "Buy Now", systemImage: "bolt.fill", tint: product.accentColor) { store.requestAddToCart(product, quantity: quantity) }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AuthView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var mobileNumber = ""
    @State private var otp = ""
    @State private var isOTPVisible = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isOTPVisible ? "Verify OTP" : "Login or Signup").font(.largeTitle.bold())
                    Text(isOTPVisible ? "Enter the demo OTP sent to your number." : "Use the sample mobile number to continue checkout.").font(.subheadline).foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    TextField("Mobile number", text: $mobileNumber)
                        .keyboardType(.numberPad)
                        .textContentType(.telephoneNumber)
                        .font(.title3)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .disabled(isOTPVisible)
                    if isOTPVisible {
                        SecureField("OTP", text: $otp)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .font(.title3)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }

                if let errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill").font(.footnote).foregroundStyle(.red)
                }

                Spacer()

                VStack(spacing: 10) {
                    Text("Demo mobile: 9990803600  |  OTP: 1234").font(.footnote).foregroundStyle(.secondary)
                    PrimaryButton(title: isOTPVisible ? "Verify and Continue" : "Send OTP", systemImage: isOTPVisible ? "checkmark.shield.fill" : "message.fill") { submit() }
                }
            }
            .padding(22)
            .navigationTitle("Secure Login")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        store.pendingProduct = nil
                        dismiss()
                    }
                }
            }
        }
    }

    private func submit() {
        errorMessage = nil
        do {
            if isOTPVisible {
                try store.verifyOTPAndLogin(mobile: mobileNumber, otp: otp)
                dismiss()
            } else {
                try store.validateMobile(mobileNumber)
                withAnimation(.snappy) { isOTPVisible = true }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct CartView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            Group {
                if store.cartItems.isEmpty {
                    EmptyStateView(title: "Your cart is empty", message: "Add products from the home screen to see them here.", systemImage: "cart")
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(store.cartItems) { item in
                                cartRow(item)
                            }
                            priceSummary
                        }
                        .padding(18)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Cart")
            .safeAreaInset(edge: .bottom) {
                if !store.cartItems.isEmpty {
                    PrimaryButton(title: "Checkout", systemImage: "creditcard.fill") { store.checkout() }
                        .padding(18)
                        .background(.ultraThinMaterial)
                }
            }
        }
    }

    private func cartRow(_ item: CartLine) -> some View {
        HStack(spacing: 14) {
            ProductImageView(product: item.product, imageName: item.product.imageNames.first ?? "shippingbox.fill", height: 88)
                .frame(width: 92)
            VStack(alignment: .leading, spacing: 8) {
                Text(item.product.name).font(.headline).lineLimit(2)
                Text(item.product.priceText).font(.subheadline.weight(.semibold))
                QuantityStepper(quantity: item.quantity) { newValue in store.updateQuantity(for: item.product, quantity: newValue) }
            }
            Spacer(minLength: 4)
            Button(role: .destructive) { store.removeFromCart(item.product) } label: { Image(systemName: "trash").frame(width: 34, height: 34) }
                .buttonStyle(.borderless)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var priceSummary: some View {
        VStack(spacing: 12) {
            summaryRow("Subtotal", value: store.cartSubtotal)
            summaryRow("Delivery", value: store.deliveryFee)
            Divider()
            summaryRow("Total", value: store.cartTotal, isBold: true)
        }
        .padding(18)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func summaryRow(_ title: String, value: Double, isBold: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value.formatted(.currency(code: "INR"))).fontWeight(isBold ? .bold : .regular)
        }
        .font(isBold ? .headline : .subheadline)
    }
}

struct OrdersView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            Group {
                if store.orders.isEmpty {
                    EmptyStateView(title: "No orders yet", message: "Completed checkouts will appear here with local demo order history.", systemImage: "shippingbox")
                } else {
                    List(store.orders, id: \.orderID) { order in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Order #\(order.orderID.prefix(8).uppercased())").font(.headline)
                            Text(order.createdAt, style: .date).font(.subheadline).foregroundStyle(.secondary)
                            HStack {
                                Text("\(order.itemCount) items")
                                Spacer()
                                Text(order.total.formatted(.currency(code: "INR"))).fontWeight(.semibold)
                            }
                            .font(.subheadline)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .navigationTitle("Orders")
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var isTestingTruxl = false
    @State private var truxlTestStatus: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    profileHeader
                    savedAddresses
                    wishlistSummary
                    orderSummary
                    truxlSDKTest
                    if store.isLoggedIn {
                        Button(role: .destructive) { store.logout() } label: {
                            Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                        }
                        .buttonStyle(.bordered)
                    } else {
                        PrimaryButton(title: "Login", systemImage: "person.crop.circle.badge.checkmark") { store.isAuthPresented = true }
                    }
                }
                .padding(18)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 72)).foregroundStyle(.black, Color(.systemGray5))
            Text(store.mobileNumber ?? "Guest User").font(.title2.bold())
            Text(store.isLoggedIn ? "Signed in with mobile number" : "Login to save cart, favorites, and orders").font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var savedAddresses: some View {
        infoCard(title: "Saved Addresses", icon: "mappin.and.ellipse") {
            Text(store.isLoggedIn ? "Home, Sector 45, Gurugram" : "Login to manage saved addresses").foregroundStyle(.secondary)
        }
    }

    private var wishlistSummary: some View {
        infoCard(title: "Wishlist", icon: "heart") {
            Text("\(store.favoriteProductIDs.count) saved products").foregroundStyle(.secondary)
        }
    }

    private var orderSummary: some View {
        infoCard(title: "Order History", icon: "clock.arrow.circlepath") {
            Text("\(store.orders.count) local demo orders").foregroundStyle(.secondary)
        }
    }

    private var truxlSDKTest: some View {
        infoCard(title: "Truxl SDK", icon: "antenna.radiowaves.left.and.right") {
            VStack(alignment: .leading, spacing: 12) {
                if let truxlTestStatus {
                    Text(truxlTestStatus)
                        .foregroundStyle(truxlTestStatus.contains("successfully") ? .green : .orange)
                } else {
                    Text("Send a live test event from the app and flush the SDK queue.")
                        .foregroundStyle(.secondary)
                }

                Button {
                    runTruxlTest()
                } label: {
                    HStack {
                        if isTestingTruxl {
                            ProgressView()
                        }
                        Label(isTestingTruxl ? "Sending" : "Send Test Event", systemImage: "paperplane.fill")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isTestingTruxl)
            }
        }
    }

    private func runTruxlTest() {
        isTestingTruxl = true
        truxlTestStatus = "Sending test event..."
        Task {
            let status = await TruxlAnalytics.sendAppTestEvent()
            await MainActor.run {
                truxlTestStatus = status
                isTestingTruxl = false
            }
        }
    }

    private func infoCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.headline)
            content().font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
