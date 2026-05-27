import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var isTestingTruxl = false
    @State private var truxlTestStatus: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    profileHeader
                    savedAddresses
                    wishlistSummary
                    orderSummary
                    truxlSDKTest

                    if store.isLoggedIn {
                        Button(role: .destructive) {
                            store.logout()
                        } label: {
                            Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                        }
                        .buttonStyle(.bordered)
                    } else {
                        PrimaryButton(title: "Login", systemImage: "person.crop.circle.badge.checkmark") {
                            store.isAuthPresented = true
                        }
                    }
                }
                .padding(18)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.black, Color(.systemGray5))
            Text(store.mobileNumber ?? "Guest User")
                .font(.title2.bold())
            Text(store.isLoggedIn ? "Signed in with mobile number" : "Login to save cart, favorites, and orders")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var savedAddresses: some View {
        infoCard(title: "Saved Addresses", icon: "mappin.and.ellipse") {
            Text(store.isLoggedIn ? "Home, Sector 45, Gurugram" : "Login to manage saved addresses")
                .foregroundStyle(.secondary)
        }
    }

    private var wishlistSummary: some View {
        infoCard(title: "Wishlist", icon: "heart") {
            Text("\(store.favoriteProductIDs.count) saved products")
                .foregroundStyle(.secondary)
        }
    }

    private var orderSummary: some View {
        infoCard(title: "Order History", icon: "clock.arrow.circlepath") {
            Text("\(store.orders.count) local demo orders")
                .foregroundStyle(.secondary)
        }
    }

    private var truxlSDKTest: some View {
        infoCard(title: "Truxl SDK", icon: "antenna.radiowaves.left.and.right") {
            VStack(alignment: .leading, spacing: 12) {
                if let truxlTestStatus {
                    Text(truxlTestStatus)
                        .foregroundStyle(truxlTestStatus.contains("successfully") ? .green : .orange)
                } else {
                    Text("Send a live test event from the app and flush the SDK queue.")
                        .foregroundStyle(.secondary)
                }

                Button {
                    runTruxlTest()
                } label: {
                    HStack {
                        if isTestingTruxl {
                            ProgressView()
                        }
                        Label(isTestingTruxl ? "Sending" : "Send Test Event", systemImage: "paperplane.fill")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isTestingTruxl)
            }
        }
    }

    private func runTruxlTest() {
        isTestingTruxl = true
        truxlTestStatus = "Sending test event..."
        Task {
            let status = await TruxlAnalytics.sendAppTestEvent()
            await MainActor.run {
                truxlTestStatus = status
                isTestingTruxl = false
            }
        }
    }

    private func infoCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
            content()
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
