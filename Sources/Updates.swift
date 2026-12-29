import Foundation

/// A dotted release version such as "0.2.1" or "v0.2.1". Anything else (e.g. "v1.0-beta") is rejected.
struct AppVersion: Comparable, CustomStringConvertible {
    let parts: [Int]

    init?(_ raw: String) {
        let s = raw.hasPrefix("v") ? String(raw.dropFirst()) : raw
        let pieces = s.split(separator: ".", omittingEmptySubsequences: false)
        let numbers = pieces.compactMap { p in p.allSatisfy { ("0"..."9").contains($0) } ? Int(p) : nil }
        guard !numbers.isEmpty, numbers.count == pieces.count else { return nil }
        parts = numbers
    }

    var description: String { parts.map(String.init).joined(separator: ".") }

    private func part(_ i: Int) -> Int { i < parts.count ? parts[i] : 0 }

    static func == (a: AppVersion, b: AppVersion) -> Bool { !(a < b) && !(b < a) }   // 1.0 == 1.0.0
    static func < (a: AppVersion, b: AppVersion) -> Bool {
        for i in 0..<max(a.parts.count, b.parts.count) where a.part(i) != b.part(i) { return a.part(i) < b.part(i) }
        return false
    }
}

/// Looks up the newest release on GitHub. It never downloads or installs anything, and only goes online when the
/// user asks for a check or has turned on the daily one.
final class UpdateChecker {
    static let releasesPage = URL(string: "https://github.com/harishkr-git/timewarp/releases")!
    private static let latestAPI = URL(string: "https://api.github.com/repos/harishkr-git/timewarp/releases/latest")!
    private static let autoKey = "autoCheckUpdates", nextKey = "nextUpdateCheck", latestKey = "latestReleaseTag"
    static let day: TimeInterval = 24 * 3600, retry: TimeInterval = 3600

    enum CheckError: LocalizedError {
        case badResponse(Int), unreadable
        var errorDescription: String? {
            switch self {
            case .badResponse(403), .badResponse(429): return "GitHub is limiting requests right now. Please try again later."
            case .badResponse(let code): return "GitHub returned an unexpected response (\(code))."
            case .unreadable: return "GitHub's reply didn't contain a release version."
            }
        }
    }

    private let defaults: UserDefaults
    let current: AppVersion?
    private(set) var isChecking = false
    /// Called on the main thread after every check.
    var onChange: (() -> Void)?

    init(current: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
         defaults: UserDefaults = .standard) {
        self.current = current.flatMap(AppVersion.init)
        self.defaults = defaults
    }

    /// Off unless the user turns it on.
    var checksDaily: Bool {
        get { defaults.bool(forKey: Self.autoKey) }
        set {
            defaults.set(newValue, forKey: Self.autoKey)
            if newValue { defaults.removeObject(forKey: Self.nextKey); checkIfDue() }
        }
    }

    /// The release tag found by the last successful check, if it is newer than this copy of the app.
    var availableTag: String? {
        guard let tag = defaults.string(forKey: Self.latestKey), let latest = AppVersion(tag),
              let current, latest > current else { return nil }
        return tag
    }

    static func page(forTag tag: String) -> URL { releasesPage.appendingPathComponent("tag").appendingPathComponent(tag) }

    static func isDue(next: Date?, now: Date) -> Bool {
        guard let next else { return true }
        return now >= next || next.timeIntervalSince(now) > day   // the latter: the clock was moved back
    }

    /// Runs the daily check when its time has come; cheap enough to call often.
    func checkIfDue(now: Date = Date()) {
        guard checksDaily, !isChecking, Self.isDue(next: defaults.object(forKey: Self.nextKey) as? Date, now: now) else { return }
        check { _ in }
    }

    /// Asks GitHub for the latest release and reports its tag on the main thread.
    func check(_ done: @escaping (Result<String, Error>) -> Void) {
        isChecking = true
        var request = URLRequest(url: Self.latestAPI, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("TimeWarp", forHTTPHeaderField: "User-Agent")
        let session = URLSession(configuration: .ephemeral)      // no cookies or cache kept
        session.dataTask(with: request) { data, response, error in
            let result = Result<String, Error> {
                if let error { throw error }
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard code == 200 else { throw CheckError.badResponse(code) }
                return try Self.tag(from: data ?? Data())
            }
            DispatchQueue.main.async {
                self.isChecking = false
                if case .success(let tag) = result { self.defaults.set(tag, forKey: Self.latestKey) }
                let wait = (try? result.get()) == nil ? Self.retry : Self.day   // e.g. offline: try again in an hour
                self.defaults.set(Date().addingTimeInterval(wait), forKey: Self.nextKey)
                self.onChange?()
                done(result)
            }
        }.resume()
        session.finishTasksAndInvalidate()
    }

    static func tag(from data: Data) throws -> String {
        struct Release: Decodable { let tag_name: String }
        guard let release = try? JSONDecoder().decode(Release.self, from: data), AppVersion(release.tag_name) != nil else {
            throw CheckError.unreadable
        }
        return release.tag_name
    }
}
