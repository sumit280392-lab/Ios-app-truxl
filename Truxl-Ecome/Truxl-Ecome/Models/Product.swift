import Foundation
import SwiftUI

enum ProductCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case fashion = "Fashion"
    case tech = "Tech"
    case home = "Home"
    case beauty = "Beauty"

    var id: String { rawValue }
}

struct Product: Identifiable, Hashable {
    let id: String
    let name: String
    let shortDescription: String
    let fullDescription: String
    let price: Decimal
    let originalPrice: Decimal?
    let rating: Double
    let reviewCount: Int
    let category: ProductCategory
    let imageNames: [String]
    let accentColor: Color

    var priceText: String {
        price.formatted(.currency(code: "INR").precision(.fractionLength(0)))
    }

    var originalPriceText: String? {
        originalPrice?.formatted(.currency(code: "INR"))
    }
}

enum ProductSort: String, CaseIterable, Identifiable {
    case recommended = "Recommended"
    case priceLowHigh = "Price: Low to High"
    case priceHighLow = "Price: High to Low"
    case rating = "Top Rated"

    var id: String { rawValue }
}

enum SampleProducts {
    static let all: [Product] = [
        Product(
            id: "air-pods-max",
            name: "AuraMax Headphones",
            shortDescription: "Wireless over-ear audio with active noise cancellation.",
            fullDescription: "Premium aluminum headphones tuned for deep bass, clear vocals, and long listening sessions. Includes active noise cancellation, transparency mode, and a soft knit canopy for all-day comfort.",
            price: 24999,
            originalPrice: 29999,
            rating: 4.8,
            reviewCount: 842,
            category: .tech,
            imageNames: ["headphones", "waveform", "hifispeaker.2"],
            accentColor: .indigo
        ),
        Product(
            id: "minimal-sneakers",
            name: "Luxe Knit Sneakers",
            shortDescription: "Breathable everyday sneakers with cushioned soles.",
            fullDescription: "A lightweight knit upper, sculpted midsole, and soft heel collar make these sneakers ideal for everyday wear without sacrificing a refined look.",
            price: 6499,
            originalPrice: 7999,
            rating: 4.6,
            reviewCount: 319,
            category: .fashion,
            imageNames: ["shoeprints.fill", "figure.walk", "sparkles"],
            accentColor: .teal
        ),
        Product(
            id: "smart-watch-pro",
            name: "PulseFit Watch Pro",
            shortDescription: "Fitness tracking, calls, and health metrics in one watch.",
            fullDescription: "Track workouts, monitor heart trends, receive calls, and stay on top of your day with a bright always-on display and multi-day battery life.",
            price: 11999,
            originalPrice: 14999,
            rating: 4.7,
            reviewCount: 587,
            category: .tech,
            imageNames: ["applewatch", "heart.fill", "figure.run"],
            accentColor: .pink
        ),
        Product(
            id: "ceramic-lamp",
            name: "Ceramic Glow Lamp",
            shortDescription: "Warm ambient lighting for bedrooms and lounges.",
            fullDescription: "A hand-finished ceramic base paired with a linen shade creates a warm, soft glow for nightstands, living rooms, and reading corners.",
            price: 3499,
            originalPrice: nil,
            rating: 4.5,
            reviewCount: 126,
            category: .home,
            imageNames: ["lamp.table.fill", "lightbulb.fill", "house.fill"],
            accentColor: .orange
        ),
        Product(
            id: "leather-tote",
            name: "Structured Leather Tote",
            shortDescription: "Premium tote with laptop sleeve and magnetic closure.",
            fullDescription: "Crafted from smooth vegan leather with a structured silhouette, padded laptop compartment, internal pockets, and a secure magnetic closure.",
            price: 8999,
            originalPrice: 10999,
            rating: 4.9,
            reviewCount: 274,
            category: .fashion,
            imageNames: ["bag.fill", "laptopcomputer", "tag.fill"],
            accentColor: .brown
        ),
        Product(
            id: "skin-serum",
            name: "Hydra Silk Serum",
            shortDescription: "Lightweight daily serum for hydrated, brighter skin.",
            fullDescription: "A fast-absorbing serum formulated with hyaluronic acid and niacinamide to support smoother texture and a fresh morning glow.",
            price: 1799,
            originalPrice: 2199,
            rating: 4.4,
            reviewCount: 198,
            category: .beauty,
            imageNames: ["drop.fill", "sparkle", "leaf.fill"],
            accentColor: .mint
        )
    ]
}
