import Foundation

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
            result = result.filter {
                $0.name.localizedLowercase.contains(query) ||
                $0.shortDescription.localizedLowercase.contains(query)
            }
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
