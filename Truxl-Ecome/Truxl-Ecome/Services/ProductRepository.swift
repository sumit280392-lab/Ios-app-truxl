import Foundation

protocol ProductRepositoryProtocol {
    func fetchProducts() async throws -> [Product]
}

struct ProductRepository: ProductRepositoryProtocol {
    func fetchProducts() async throws -> [Product] {
        SampleProducts.all
    }
}
