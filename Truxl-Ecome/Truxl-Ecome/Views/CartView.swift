import SwiftUI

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
                    PrimaryButton(title: "Checkout", systemImage: "creditcard.fill") {
                        store.checkout()
                    }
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
                Text(item.product.name)
                    .font(.headline)
                    .lineLimit(2)

                Text(item.product.priceText)
                    .font(.subheadline.weight(.semibold))

                QuantityStepper(quantity: item.quantity) { newValue in
                    store.updateQuantity(for: item.product, quantity: newValue)
                }
            }

            Spacer(minLength: 4)

            Button(role: .destructive) {
                store.removeFromCart(item.product)
            } label: {
                Image(systemName: "trash")
                    .frame(width: 34, height: 34)
            }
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

    private func summaryRow(_ title: String, value: Decimal, isBold: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value.formatted(.currency(code: "INR")))
                .fontWeight(isBold ? .bold : .regular)
        }
        .font(isBold ? .headline : .subheadline)
    }
}
