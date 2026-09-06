import Foundation

/// Validates the browser response before accepting either a code or an error.
/// Provider descriptions are deliberately omitted: they can contain account,
/// tenant and request identifiers that do not belong in a shareable UI error.
public enum MicrosoftOAuthCallback {
    public enum Failure: Error, Equatable, LocalizedError {
        case invalidState
        case missingCode
        case denied
        case organizationPolicy
        case providerFailure

        public var errorDescription: String? {
            switch self {
            case .invalidState: return "Microsoft sign-in returned an invalid response. Try signing in again."
            case .missingCode: return "Microsoft sign-in did not return an authorization code."
            case .denied: return "Microsoft sign-in was not approved. You can try again."
            case .organizationPolicy: return "Your organization requires approval for this Microsoft connection. Local Teams controls remain available."
            case .providerFailure: return "Microsoft could not complete sign-in. Try again from Settings."
            }
        }
    }

    public static func authorizationCode(from url: URL, expectedState: String) throws -> String {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let states = items.filter { $0.name == "state" }
        guard !expectedState.isEmpty, states.count == 1, states[0].value == expectedState else {
            throw Failure.invalidState
        }
        if let error = items.first(where: { $0.name == "error" })?.value {
            let description = items.first(where: { $0.name == "error_description" })?.value ?? ""
            if ["65001", "65004", "90094", "90093", "53003"].contains(where: description.contains) {
                throw Failure.organizationPolicy
            }
            throw error == "access_denied" ? Failure.denied : Failure.providerFailure
        }
        let codes = items.filter { $0.name == "code" }
        guard codes.count == 1, let code = codes[0].value, !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw Failure.missingCode
        }
        return code
    }
}
