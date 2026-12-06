import Foundation
import Security

/// Stores the LLM API key in the macOS Keychain.
///
/// The value is cached after the first read, so the Keychain isn't queried on every translation.
@MainActor
enum APIKeyStore {
    private static let service = "dev.frankiewicz.Translator"
    private static let account = "api-key"

    private static var cachedKey: String??

    static var hasKey: Bool { !(load() ?? "").isBlank }

    static func load() -> String? {
        if let cachedKey { return cachedKey }

        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status != errSecSuccess && status != errSecItemNotFound {
            Log.keychain.error("Reading the API key failed: \(status)")
        }
        let key = status == errSecSuccess ? (item as? Data).flatMap { String(data: $0, encoding: .utf8) } : nil
        cachedKey = .some(key)
        return key
    }

    @discardableResult
    static func save(_ key: String) -> Bool {
        delete()
        var attributes = baseQuery
        attributes[kSecValueData as String] = Data(key.utf8)
        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else {
            Log.keychain.error("Saving the API key failed: \(status)")
            return false
        }
        cachedKey = .some(key)
        return true
    }

    static func delete() {
        let status = SecItemDelete(baseQuery as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            Log.keychain.error("Deleting the API key failed: \(status)")
        }
        cachedKey = .some(nil)
    }

    /// Moves a key stored under another Keychain service into this store. Does nothing when a
    /// key is already stored here or none exists there.
    static func importKey(fromService legacyService: String) {
        guard !hasKey else { return }
        var query = baseQuery(service: legacyService)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let key = (item as? Data).flatMap({ String(data: $0, encoding: .utf8) }), !key.isBlank,
              save(key)
        else { return }
        SecItemDelete(baseQuery(service: legacyService) as CFDictionary)
        Log.keychain.info("Imported the API key from \(legacyService, privacy: .public)")
    }

    private static var baseQuery: [String: Any] { baseQuery(service: service) }

    private static func baseQuery(service: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}
