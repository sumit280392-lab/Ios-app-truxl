import SwiftUI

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
                            Text("Order #\(order.orderID.prefix(8).uppercased())")
                                .font(.headline)
                            Text(order.createdAt, style: .date)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            HStack {
                                Text("\(order.itemCount) items")
                                Spacer()
                                Text(order.total.formatted(.currency(code: "INR")))
                                    .fontWeight(.semibold)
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
