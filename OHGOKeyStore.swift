import Foundation
import Security

/// Stores the user's OHGO public API key in the iOS Keychain rather than source control.
final class OHGOKeyStore {
    private let service = "com.roadit.ohgo"
    private let account = "public-api-key"
    var key: String? {
        get {
            let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
            var item: CFTypeRef?
            guard SecItemCopyMatching(q as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
            return String(data: data, encoding: .utf8)
        }
        set {
            let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
            SecItemDelete(q as CFDictionary)
            guard let value = newValue?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty,
                  let data = value.data(using: .utf8) else { return }
            var add = q; add[kSecValueData as String] = data
            SecItemAdd(add as CFDictionary, nil)
        }
    }
}
