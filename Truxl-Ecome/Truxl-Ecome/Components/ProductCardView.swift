import SwiftUI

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
