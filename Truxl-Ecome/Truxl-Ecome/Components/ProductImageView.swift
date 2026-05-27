import SwiftUI

struct ProductImageView: View {
    let product: Product
    let imageName: String
    var height: CGFloat = 160

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [product.accentColor.opacity(0.25), Color(.systemGray6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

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
