import AppKit

struct Browser: Decodable {
    let app: URL

    init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer()
        let name = try value.decode(String.self)
        let identifiers = ["Safari": "com.apple.Safari", "Google Chrome": "com.google.Chrome"]
        let id = identifiers[name] ?? name
        guard id.caseInsensitiveCompare(Bundle.main.bundleIdentifier ?? "") != .orderedSame,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else {
            throw DecodingError.dataCorruptedError(in: value, debugDescription: "Invalid browser: \(name)")
        }
        app = url
    }
}

struct Rule: Decodable {
    let browser: Browser
    let contains, domains, hostPaths: [String]

    enum CodingKeys: CodingKey { case browser, contains, domains, hostPaths }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func patterns(_ key: CodingKeys) throws -> [String] {
            guard values.contains(key) else { return [] }
            return try values.decode([String].self, forKey: key).map { $0.lowercased() }
        }
        browser = try values.decode(Browser.self, forKey: .browser)
        contains = try patterns(.contains)
        domains = try patterns(.domains)
        hostPaths = try patterns(.hostPaths)
        let all = contains + domains + hostPaths
        if all.isEmpty || all.contains("") {
            throw DecodingError.dataCorruptedError(forKey: .browser, in: values, debugDescription: "Missing or empty pattern")
        }
    }
}

struct Config: Decodable {
    let `default`: Browser
    let rules: [Rule]

    func route(_ url: URL) -> URL {
        let text = url.absoluteString.lowercased()
        let host = url.host?.lowercased() ?? ""
        for rule in rules {
            if rule.contains.contains(where: { text.contains($0) }) ||
                rule.domains.contains(where: { host == $0 || host.hasSuffix("." + $0) }) {
                return rule.browser.app
            }
            if !host.isEmpty && !rule.hostPaths.isEmpty {
                let path = url.path.lowercased()
                let hostPath = host + (path.isEmpty ? "/" : path)
                if rule.hostPaths.contains(where: { fnmatch($0, hostPath, FNM_PATHNAME) == 0 }) {
                    return rule.browser.app
                }
            }
        }
        return self.default.app
    }
}

final class Router: NSObject, NSApplicationDelegate {
    private let safari = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Safari")
    private var config: Config?
    private var watchers: [DispatchSourceFileSystemObject] = []

    func watch(_ file: URL) {
        watchers.forEach { $0.cancel() }
        // In-place writes change the file; atomic saves and symlink swaps change its parents.
        let target = file.resolvingSymlinksInPath()
        let paths = Set([file.deletingLastPathComponent(), target.deletingLastPathComponent(), target])
        watchers = paths.compactMap { path in
            let fd = open(path.path, O_EVTONLY)
            guard fd >= 0 else { return nil }
            let source = DispatchSource.makeFileSystemObjectSource(
                fileDescriptor: fd, eventMask: [.write, .rename, .delete], queue: .main)
            source.setCancelHandler { close(fd) }
            source.setEventHandler { [weak self] in self?.watch(file) }
            source.activate()
            return source
        }
        do {
            config = try JSONDecoder().decode(Config.self, from: Data(contentsOf: file))
        } catch {
            NSLog("Cannot load %@; keeping previous routing rules: %@", file.path, error.localizedDescription)
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let app = config?.route(url) ?? safari else { continue }
            let options = NSWorkspace.OpenConfiguration()
            NSWorkspace.shared.open([url], withApplicationAt: app, configuration: options) { [safari] _, error in
                if error != nil, let safari, app != safari {
                    NSWorkspace.shared.open([url], withApplicationAt: safari, configuration: options, completionHandler: nil)
                }
            }
        }
    }
}

let application = NSApplication.shared
let router = Router()
application.delegate = router
router.watch(URL.homeDirectory.appending(path: ".config/traffic-control/config.json"))
application.run()
