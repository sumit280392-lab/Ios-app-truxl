import SwiftUI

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
                            Text(product.name)
                                .font(.title.bold())
                            RatingView(rating: product.rating, reviewCount: product.reviewCount)
                        }

                        Spacer()

                        Button {
                            store.toggleFavorite(product)
                        } label: {
                            Image(systemName: store.favoriteProductIDs.contains(product.id) ? "heart.fill" : "heart")
                                .foregroundStyle(store.favoriteProductIDs.contains(product.id) ? .red : .primary)
                                .frame(width: 42, height: 42)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                        }
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(product.priceText)
                            .font(.title3.bold())
                        if let original = product.originalPriceText {
                            Text(original)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .strikethrough()
                        }
                    }

                    Text(product.fullDescription)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)

                    HStack {
                        Text("Quantity")
                            .font(.headline)
                        Spacer()
                        QuantityStepper(quantity: quantity) { quantity = $0 }
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        PrimaryButton(title: "Add to Cart", systemImage: "cart.badge.plus") {
                            store.requestAddToCart(product, quantity: quantity)
                        }

                        PrimaryButton(title: "Buy Now", systemImage: "bolt.fill", tint: product.accentColor) {
                            store.requestAddToCart(product, quantity: quantity)
                        }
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
