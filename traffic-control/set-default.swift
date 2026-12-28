import AppKit

let workspace = NSWorkspace.shared
let app = URL.homeDirectory.appending(path: "Applications/Traffic Control.app")
guard Bundle(url: app)?.bundleIdentifier == "com.andrephilipsson.TrafficControl" else {
    print("Run ./bin/mise run traffic-control:install first.")
    exit(1)
}

let setDefault: (URL, String) async throws -> Void = workspace.setDefaultApplication(at:toOpenURLsWithScheme:)
for scheme in ["https", "http"] {
    let url = URL(string: "\(scheme)://example.org/")!
    if workspace.urlForApplication(toOpen: url)?.path == app.path { continue }
    do {
        try await setDefault(app, scheme)
    } catch {
        print("Could not set the \(scheme) handler: \(error.localizedDescription)")
        exit(1)
    }
}
