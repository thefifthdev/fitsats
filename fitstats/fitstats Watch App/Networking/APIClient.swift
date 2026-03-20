// APIClient.swift — FitSats Watch App Backend Communication

import Foundation

// Mirrors backend/src/server.ts `WatchState` shape (wrapped by `GET /watch/state/:watchUserId`).
struct BackendWatchState: Codable {
    var watchUserId: String
    var walletAddress: String
    var streak: Int
    var lastWorkoutHash: String
    var lastSubmissionTs: Int
    var lastTxId: String
    var pendingRewards: String
    var lastAction: String
}

struct WatchStateResponse: Codable {
    var status: String
    var state: BackendWatchState
}

struct TxResponse: Codable {
    var status: String
    var txId: String?
    var workoutHash: String?
    var idempotent: Bool?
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
    private let bearerToken: String?

    private init() {
        // Uses build config — default to backend dev port used across docs and TS runner.
        baseURL = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String
            ?? "http://localhost:3001"
        bearerToken = Bundle.main.object(forInfoDictionaryKey: "WATCH_SESSION_TOKEN") as? String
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
        if let token = bearerToken, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            let http = response as! HTTPURLResponse
            guard 200..<300 ~= http.statusCode else {
                let msg = parseServerError(from: data)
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

    private func parseServerError(from data: Data) -> String {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            let err = json["error"] as? String
            let detail = json["message"] as? String
            let combined = [err, detail].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            if !combined.isEmpty {
                return combined.joined(separator: ": ")
            }
        }
        return String(data: data, encoding: .utf8) ?? "Unknown error"
    }

    func fetchState(watchUserId: String) async throws -> BackendWatchState {
        let res: WatchStateResponse = try await request(path: "/watch/state/\(watchUserId)")
        return res.state
    }

    func joinChallenge(
        watchUserId: String,
        walletAddress: String,
        challengeId: Int,
        sbtcAmount: Int,
        usdcxAmount: Int
    ) async throws -> TxResponse {
        return try await request(
            path: "/watch/join-challenge",
            method: "POST",
            body: [
                "watchUserId": watchUserId,
                "walletAddress": walletAddress,
                "challengeId": challengeId,
                "sbtcAmount": sbtcAmount,
                "usdcxAmount": usdcxAmount,
            ]
        )
    }

    func verifyAndSubmit(
        watchUserId: String,
        walletAddress: String,
        steps: Int,
        timestamp: Int,
        deviceSig: String
    ) async throws -> TxResponse {
        return try await request(
            path: "/watch/verify-and-submit",
            method: "POST",
            body: [
                "watchUserId": watchUserId,
                "walletAddress": walletAddress,
                "steps": steps,
                "timestamp": timestamp,
                "deviceSig": deviceSig,
            ]
        )
    }

    func claimRewards(watchUserId: String, walletAddress: String) async throws -> TxResponse {
        return try await request(
            path: "/watch/claim-rewards",
            method: "POST",
            body: ["watchUserId": watchUserId, "walletAddress": walletAddress]
        )
    }
}
