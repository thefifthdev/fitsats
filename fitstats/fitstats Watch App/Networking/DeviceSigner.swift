import CryptoKit
import Foundation

enum DeviceSigner {
    static func signature(
        watchUserId: String,
        walletAddress: String,
        steps: Int,
        timestamp: Int
    ) -> String? {
        guard let secret = Bundle.main.object(forInfoDictionaryKey: "DEVICE_SHARED_SECRET") as? String else {
            return nil
        }
        if secret.isEmpty { return nil }

        let message = "\(watchUserId):\(walletAddress):\(steps):\(timestamp)"
        let key = SymmetricKey(data: Data(secret.utf8))
        let digest = HMAC<SHA256>.authenticationCode(for: Data(message.utf8), using: key)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
