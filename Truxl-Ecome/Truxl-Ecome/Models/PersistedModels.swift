import Foundation
import SwiftData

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
    var total: Decimal
    var itemCount: Int

    init(orderID: String = UUID().uuidString, createdAt: Date = .now, total: Decimal, itemCount: Int) {
        self.orderID = orderID
        self.createdAt = createdAt
        self.total = total
        self.itemCount = itemCount
    }
}

struct CartLine: Identifiable, Hashable {
    let product: Product
    var quantity: Int

    var id: String { product.id }
    var lineTotal: Decimal { product.price * Decimal(quantity) }
}
