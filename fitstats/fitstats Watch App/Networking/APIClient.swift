// APIClient.swift — FitSats Watch App Backend Communication

import Foundation

struct WatchState: Codable {
    var streak: Int
    var stakedSBTC: Double
    var stakedUSDCx: Double
    var pendingRewards: Double
    var poolBalance: Double
    var challengeActive: Bool
    var blocksUntilDeadline: Int
    var statusMessage: String
    var walletAddress: String

    enum CodingKeys: String, CodingKey {
        case streak, stakedSBTC = "staked_sbtc", stakedUSDCx = "staked_usdcx"
        case pendingRewards = "pending_rewards", poolBalance = "pool_balance"
        case challengeActive = "challenge_active"
        case blocksUntilDeadline = "blocks_until_deadline"
        case statusMessage = "status_message"
        case walletAddress = "wallet_address"
    }
}

struct TxResponse: Codable {
    var txId: String?
    var status: String
    var message: String?
    enum CodingKeys: String, CodingKey {
        case txId = "tx_id", status, message
    }
}

enum APIError: LocalizedError {
    case network(String)
    case server(Int, String)
    case decode(String)
    case noWallet

    var errorDescription: String? {
        switch self {
        case .network(let m): return "Network: \(m)"
        case .server(let c, let m): return "Server \(c): \(m)"
        case .decode(let m): return "Decode: \(m)"
        case .noWallet: return "No wallet address set"
        }
    }
}

class APIClient {
    static let shared = APIClient()
    private let baseURL: String

    private init() {
        // Uses build config — default to localhost for simulator
        baseURL = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String
            ?? "http://localhost:3000"
    }

    private func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.network("Invalid URL: \(baseURL)\(path)")
        }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body = body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            let http = response as! HTTPURLResponse
            guard 200..<300 ~= http.statusCode else {
                let msg = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw APIError.server(http.statusCode, msg)
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw APIError.decode(error.localizedDescription)
            }
        } catch let e as APIError {
            throw e
        } catch {
            throw APIError.network(error.localizedDescription)
        }
    }

    func fetchState(watchUserId: String) async throws -> WatchState {
        return try await request(path: "/watch/state/\(watchUserId)")
    }

    func joinChallenge(watchUserId: String, sBTCAmount: Int, uSDCxAmount: Int) async throws -> TxResponse {
        return try await request(
            path: "/watch/join",
            method: "POST",
            body: ["watch_user_id": watchUserId, "sbtc_amount": sBTCAmount, "usdcx_amount": uSDCxAmount]
        )
    }

    func submitWorkoutProof(watchUserId: String) async throws -> TxResponse {
        return try await request(
            path: "/watch/submit-workout",
            method: "POST",
            body: ["watch_user_id": watchUserId]
        )
    }

    func claimRewards(watchUserId: String, walletAddress: String) async throws -> TxResponse {
        return try await request(
            path: "/watch/claim",
            method: "POST",
            body: ["watch_user_id": watchUserId, "wallet_address": walletAddress]
        )
    }

    func updateWalletAddress(watchUserId: String, walletAddress: String) async throws -> TxResponse {
        return try await request(
            path: "/watch/wallet",
            method: "POST",
            body: ["watch_user_id": watchUserId, "wallet_address": walletAddress]
        )
    }
}
