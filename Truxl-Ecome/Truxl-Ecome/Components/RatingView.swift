import SwiftUI

struct RatingView: View {
    let rating: Double
    let reviewCount: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)
            Text(String(format: "%.1f", rating))
                .fontWeight(.semibold)
            Text("(\(reviewCount))")
                .foregroundStyle(.secondary)
        }
        .font(.footnote)
    }
}
