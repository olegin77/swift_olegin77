import Foundation
import UIKit

/// Sends app errors to a Telegram bot for real-time monitoring.
///
/// Setup:
///   1. Message your bot in Telegram (search by username).
///   2. Open https://api.telegram.org/bot<TOKEN>/getUpdates in a browser.
///   3. Find "chat": {"id": XXXXXX} and set it via configure(chatId:) in tezco_iosApp.
final class TelegramErrorTracker {
    static let shared = TelegramErrorTracker()

    // MARK: - Configuration

    private let botToken = "8725336079:AAHPMKWj_-yDfzxsD2C_kLskub_KlbLXVdo"

    /// Your Telegram chat ID. Call configure(chatId:) on app launch.
    private var chatId: String = ""

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        return URLSession(configuration: config)
    }()

    /// Tracks recently sent error keys to avoid spamming duplicate errors.
    private var recentErrors: [String: Date] = [:]
    private let deduplicateWindow: TimeInterval = 60
    private let queue = DispatchQueue(label: "com.tezco.errortracker", qos: .utility)

    private init() {}

    /// Call once at app launch with your Telegram chat ID.
    func configure(chatId: String) {
        self.chatId = chatId
    }

    // MARK: - Public API

    /// Track any Swift Error (e.g. from catch blocks in ViewModels).
    func track(_ error: Error, context: String? = nil) {
        guard !chatId.isEmpty else { return }
        // Don't report cancellations
        if (error as? URLError)?.code == .cancelled { return }

        let key = "\(type(of: error)):\(error.localizedDescription)"
        send(key: key, message: buildGenericMessage(error: error, context: context))
    }

    /// Track API-level errors with endpoint context.
    func trackAPIError(_ error: APIError, endpoint: String, method: String) {
        guard !chatId.isEmpty else { return }
        // Skip expected auth flow errors
        if case .unauthorized = error { return }
        // Skip client-side 4xx that are user-facing (422 = validation, 404 = not found)
        if case .httpError(let code, _) = error, (400...499).contains(code) && code != 400 && code != 403 { return }

        let key = "api:\(method):\(endpoint):\(error.localizedDescription)"
        send(key: key, message: buildAPIMessage(error: error, endpoint: endpoint, method: method))
    }

    /// Send a plain text message (for custom events, warnings, etc.).
    func trackMessage(_ text: String, level: Level = .error) {
        guard !chatId.isEmpty else { return }
        send(key: "\(level):\(text)", message: buildCustomMessage(text: text, level: level))
    }

    // MARK: - Deduplication + Dispatch

    private func send(key: String, message: String) {
        queue.async { [weak self] in
            guard let self else { return }
            if let last = self.recentErrors[key], Date().timeIntervalSince(last) < self.deduplicateWindow {
                return
            }
            self.recentErrors[key] = Date()
            // Clean up old entries occasionally
            if self.recentErrors.count > 200 {
                let cutoff = Date().addingTimeInterval(-self.deduplicateWindow * 2)
                self.recentErrors = self.recentErrors.filter { $0.value > cutoff }
            }
            self.sendToTelegram(message)
        }
    }

    // MARK: - Message Builders

    private func buildGenericMessage(error: Error, context: String?) -> String {
        var lines: [String] = []
        lines.append("🚨 *Error — Tezco iOS*")
        lines.append("```")
        if let ctx = context { lines.append("Context : \(ctx)") }
        lines.append("Type    : \(type(of: error))")
        lines.append("Message : \(error.localizedDescription)")
        lines.append("```")
        lines.append(metaBlock())
        return lines.joined(separator: "\n")
    }

    private func buildAPIMessage(error: APIError, endpoint: String, method: String) -> String {
        var lines: [String] = []
        lines.append("🔴 *API Error — Tezco iOS*")
        lines.append("```")
        lines.append("Endpoint: \(method) \(endpoint)")
        switch error {
        case .httpError(let code, let msg):
            lines.append("HTTP    : \(code)")
            if let m = msg { lines.append("Server  : \(m)") }
        case .networkError(let err):
            lines.append("Network : \(err.localizedDescription)")
        case .decodingError(let err):
            lines.append("Decode  : \(err.localizedDescription)")
        case .timeout:
            lines.append("Error   : Request timed out")
        case .invalidURL:
            lines.append("Error   : Invalid URL")
        case .noData:
            lines.append("Error   : No data received")
        default:
            lines.append("Error   : \(error.localizedDescription)")
        }
        lines.append("```")
        lines.append(metaBlock())
        return lines.joined(separator: "\n")
    }

    private func buildCustomMessage(text: String, level: Level) -> String {
        var lines: [String] = []
        lines.append("\(level.emoji) *\(level.title) — Tezco iOS*")
        lines.append("```")
        lines.append(text)
        lines.append("```")
        lines.append(metaBlock())
        return lines.joined(separator: "\n")
    }

    private func metaBlock() -> String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build   = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        let model   = UIDevice.current.model
        let os      = UIDevice.current.systemVersion
        let fmt     = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd HH:mm:ss"
        fmt.timeZone   = TimeZone(identifier: "UTC")
        let time = fmt.string(from: Date()) + " UTC"
        return "_v\(version) (\(build)) · \(model) iOS \(os) · \(time)_"
    }

    // MARK: - Telegram API

    private func sendToTelegram(_ message: String) {
        guard let url = URL(string: "https://api.telegram.org/bot\(botToken)/sendMessage") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["chat_id": chatId, "text": message, "parse_mode": "Markdown"]
        guard let data = try? JSONSerialization.data(withJSONObject: body) else { return }
        req.httpBody = data
        session.dataTask(with: req) { _, _, error in
            if let error {
                print("⚠️ [TelegramTracker] Failed to send: \(error.localizedDescription)")
            }
        }.resume()
    }

    // MARK: - Level

    enum Level: String {
        case info, warning, error, critical

        var emoji: String {
            switch self {
            case .info:     return "ℹ️"
            case .warning:  return "⚠️"
            case .error:    return "🔴"
            case .critical: return "💥"
            }
        }

        var title: String {
            switch self {
            case .info:     return "Info"
            case .warning:  return "Warning"
            case .error:    return "Error"
            case .critical: return "Critical"
            }
        }
    }
}
