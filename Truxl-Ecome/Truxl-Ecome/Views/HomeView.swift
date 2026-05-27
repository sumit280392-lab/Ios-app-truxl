import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedProduct: Product?

    private let columns = [
        GridItem(.adaptive(minimum: 156), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    categoryFilters
                    sortPicker

                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 260)
                    } else if viewModel.filteredProducts.isEmpty {
                        EmptyStateView(title: "No products found", message: "Try a different search, category, or sort option.", systemImage: "magnifyingglass")
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(viewModel.filteredProducts) { product in
                                ProductCardView(
                                    product: product,
                                    isFavorite: store.favoriteProductIDs.contains(product.id),
                                    onOpen: { selectedProduct = product },
                                    onFavorite: { store.toggleFavorite(product) },
                                    onAddToCart: { store.requestAddToCart(product) }
                                )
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
            Text("Curated for you")
                .font(.largeTitle.weight(.bold))
            Text("Premium essentials across style, tech, home, and beauty.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ProductCategory.allCases) { category in
                    Button {
                        withAnimation(.snappy) {
                            viewModel.selectedCategory = category
                        }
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
