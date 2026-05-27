import Foundation
#if canImport(TruxlSDK)
import TruxlSDK
#endif

enum TruxlAnalytics {
    static let projectToken = "trxl_proj_demo_123"
    static let clientSecret = "demo-secret-key-256bit-0123456789abcdef"
    static let endpoint = "https://ingestion.api.stage.truxl.com"

    static func configure() {
        #if canImport(TruxlSDK)
        Truxl.initialize(
            config: TruxlConfig.Builder(
                projectToken: projectToken,
                clientSecret: clientSecret
            )
            .apiEndpoint(endpoint)
            .batchSize(20)
            .flushIntervalMs(5000)
            .build()
        )
        #endif
    }

    static func identify(mobileNumber: String) {
        #if canImport(TruxlSDK)
        Truxl.identify("mobile-\(mobileNumber)", traits: ["mobile_number": mobileNumber])
        #endif
    }

    static func trackAddToCart(product: Product, quantity: Int) {
        #if canImport(TruxlSDK)
        Truxl.track("add_to_cart", properties: [
            "product_id": product.id,
            "product_name": product.name,
            "category": product.category.rawValue,
            "price": product.price,
            "quantity": quantity
        ])
        #endif
    }

    static func trackCheckout(total: Decimal, itemCount: Int) {
        #if canImport(TruxlSDK)
        Truxl.track("checkout", properties: [
            "total": NSDecimalNumber(decimal: total).doubleValue,
            "item_count": itemCount
        ])
        #endif
    }

    static func sendAppTestEvent() async -> String {
        #if canImport(TruxlSDK)
        let testID = UUID().uuidString
        configure()
        Truxl.track("app_test_event", properties: [
            "test_id": testID,
            "source": "profile_debug_button",
            "timestamp_ms": Int(Date().timeIntervalSince1970 * 1000)
        ])
        Truxl.flush()
        try? await Task.sleep(for: .seconds(8))

        let queuedEvents = UserDefaults.standard.string(forKey: "truxl_event_queue") ?? "[]"
        if queuedEvents.contains(testID) {
            return "Event queued for retry. Check network or endpoint status."
        }
        return "Test event flushed successfully."
        #else
        return "TruxlSDK is not linked to this app target."
        #endif
    }
}
