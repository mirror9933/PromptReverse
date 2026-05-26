import Foundation
import CryptoKit
import Security

final class EncryptionService {
    private static let keychainService = "com.promptreverse.encryption"
    private static let keychainAccount = "master-key"

    private var masterKey: SymmetricKey
    let isNewKey: Bool

    init() throws {
        if let existing = Self.loadMasterKey() {
            self.masterKey = existing
            self.isNewKey = false
        } else {
            let key = SymmetricKey(size: .bits256)
            try Self.storeMasterKey(key)
            self.masterKey = key
            self.isNewKey = true
        }
    }

    // MARK: - Keychain

    private static func loadMasterKey() -> SymmetricKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return SymmetricKey(data: data)
    }

    private static func storeMasterKey(_ key: SymmetricKey) throws {
        let data = key.withUnsafeBytes { Data($0) }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw EncryptionError.keychainWriteFailed(status)
        }
    }

    // MARK: - Encrypt/Decrypt

    func encrypt(_ plaintext: String) throws -> Data {
        guard let plainData = plaintext.data(using: .utf8) else {
            throw EncryptionError.invalidUTF8
        }
        let sealed = try AES.GCM.seal(plainData, using: masterKey)
        return sealed.combined!
    }

    func decrypt(_ combined: Data) throws -> String {
        let sealed = try AES.GCM.SealedBox(combined: combined)
        let decrypted = try AES.GCM.open(sealed, using: masterKey)
        guard let text = String(data: decrypted, encoding: .utf8) else {
            throw EncryptionError.invalidUTF8
        }
        return text
    }

    // MARK: - Config persistence

    func saveConfigs(_ configs: [ProviderConfig], to url: URL) throws {
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(configs)
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw EncryptionError.invalidUTF8
        }
        let encrypted = try encrypt(jsonString)
        try encrypted.write(to: url, options: .atomic)
    }

    func loadConfigs(from url: URL) throws -> [ProviderConfig] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let encrypted = try Data(contentsOf: url)

        do {
            let jsonString = try decrypt(encrypted)
            guard let jsonData = jsonString.data(using: .utf8) else {
                throw EncryptionError.invalidUTF8
            }
            return try JSONDecoder().decode([ProviderConfig].self, from: jsonData)
        } catch {
            // 密钥变更导致解密失败 — 备份旧文件并返回空
            let backupURL = url.appendingPathExtension("bak." + ISO8601DateFormatter().string(from: Date()))
            try? FileManager.default.copyItem(at: url, to: backupURL)
            throw EncryptionError.decryptionFailed
        }
    }
}

enum EncryptionError: LocalizedError {
    case keychainWriteFailed(OSStatus)
    case invalidUTF8
    case decryptionFailed

    var errorDescription: String? {
        switch self {
        case .keychainWriteFailed(let status): return "Keychain 写入失败，状态码 \(status)"
        case .invalidUTF8: return "UTF-8 编码/解码错误"
        case .decryptionFailed: return "密钥已变更，配置已备份为 .bak 文件，请重新输入 API Key"
        }
    }
}
