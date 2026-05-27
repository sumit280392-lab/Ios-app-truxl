import Foundation

enum AuthError: LocalizedError {
    case invalidMobile
    case invalidOTP

    var errorDescription: String? {
        switch self {
        case .invalidMobile:
            return "Enter the sample mobile number 9990803600."
        case .invalidOTP:
            return "Incorrect OTP. Use 1234 for demo login."
        }
    }
}

struct AuthService {
    static let validMobileNumber = "9990803600"
    static let validOTP = "1234"

    func validateMobile(_ mobileNumber: String) throws {
        guard mobileNumber == Self.validMobileNumber else {
            throw AuthError.invalidMobile
        }
    }

    func verifyOTP(_ otp: String) throws {
        guard otp == Self.validOTP else {
            throw AuthError.invalidOTP
        }
    }
}
