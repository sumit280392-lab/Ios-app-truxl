import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var mobileNumber = ""
    @State private var otp = ""
    @State private var isOTPVisible = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isOTPVisible ? "Verify OTP" : "Login or Signup")
                        .font(.largeTitle.bold())
                    Text(isOTPVisible ? "Enter the demo OTP sent to your number." : "Use the sample mobile number to continue checkout.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    TextField("Mobile number", text: $mobileNumber)
                        .keyboardType(.numberPad)
                        .textContentType(.telephoneNumber)
                        .font(.title3)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .disabled(isOTPVisible)

                    if isOTPVisible {
                        SecureField("OTP", text: $otp)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .font(.title3)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }

                if let errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Spacer()

                VStack(spacing: 10) {
                    Text("Demo mobile: 9990803600  |  OTP: 1234")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    PrimaryButton(title: isOTPVisible ? "Verify and Continue" : "Send OTP", systemImage: isOTPVisible ? "checkmark.shield.fill" : "message.fill") {
                        submit()
                    }
                }
            }
            .padding(22)
            .navigationTitle("Secure Login")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        store.pendingProduct = nil
                        dismiss()
                    }
                }
            }
        }
    }

    private func submit() {
        errorMessage = nil
        do {
            if isOTPVisible {
                try store.verifyOTPAndLogin(mobile: mobileNumber, otp: otp)
                dismiss()
            } else {
                try store.validateMobile(mobileNumber)
                withAnimation(.snappy) {
                    isOTPVisible = true
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
