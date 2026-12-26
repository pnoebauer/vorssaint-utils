// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

#if VORSSAINT_DEVELOPMENT
import AppKit

/// Local experiment. The separate Services helper also sends this URL.
/// Production must authenticate the extension and give Services its own entry point.
enum FinderWindowService {
    static func handleOpenURLs(_ urls: [URL]) -> Bool {
        guard urls.count == 1, let url = urls.first,
              url.scheme == FinderNewFileRequest.scheme, url.host == "window" else { return false }
        let path = url.path
        guard url.user == nil, url.password == nil, url.port == nil,
              url.query == nil, url.fragment == nil, url.absoluteString.utf8.count <= 32_768,
              path.hasPrefix("/"), !path.utf8.contains(0),
              FinderNewFileRequest.isWindowFolder(URL(fileURLWithPath: path)) else {
            NSSound.beep()
            return true
        }
        let result = AppleScriptRunner.run("""
            set destinationFolder to (POSIX file \(AppleScriptRunner.literal(path))) as alias
            tell application "Finder"
                set createdWindow to make new Finder window to destinationFolder
                \(FinderWindowPlacement.commands())
                activate
            end tell
            """)
        if !result.ok {
            let alert = NSAlert()
            alert.messageText = "Could not open a Finder window"
            alert.informativeText = result.output
            alert.runModal()
        }
        return true
    }
}
#endif
