// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit

enum FinderWindowPlacement {
    static func layout(source: CGRect, work: CGRect) -> (original: CGRect, new: CGRect) {
        let right = work.maxX - source.maxX
        let left = source.minX - work.minX
        let minimum: CGFloat = 500
        if work.contains(source), max(left, right) >= minimum {
            let useRight = right >= max(source.width, minimum) || right >= left
            let width = min(max(source.width, minimum), useRight ? right : left)
            return (source, CGRect(x: useRight ? source.maxX : source.minX - width,
                                   y: source.minY, width: width, height: source.height))
        }
        // Use one shared seam even on an odd-width display.
        let seam = floor(work.midX)
        let height = min(source.height, work.height)
        let y = min(max(source.minY, work.minY), work.maxY - height)
        return (CGRect(x: work.minX, y: y, width: seam - work.minX, height: height),
                CGRect(x: seam, y: y, width: work.maxX - seam, height: height))
    }

    static func workArea(for source: CGRect, screens: [CGRect]) -> CGRect? {
        guard source.width > 0, source.height > 0 else { return nil }
        func overlap(_ screen: CGRect) -> CGFloat {
            let area = screen.intersection(source)
            return area.isNull ? 0 : area.width * area.height
        }
        guard let work = screens.max(by: { overlap($0) < overlap($1) }),
              overlap(work) > 0, work.width >= 1000 else { return nil }
        return work
    }

    #if VORSSAINT_DEVELOPMENT
    static func commands() -> String {
        // Capture the source before creating a window changes Finder's front window.
        let snapshot = AppleScriptRunner.run("""
            tell application "Finder"
                if (count of Finder windows) is 0 then return ""
                set w to front Finder window
                set AppleScript's text item delimiters to ","
                return ({id of w} & (bounds of w)) as text
            end tell
            """)
        let v = snapshot.output.split(separator: ",").compactMap { Int($0) }
        guard snapshot.ok, v.count == 5, let top = NSScreen.screens.first?.frame.maxY else { return "" }
        let source = CGRect(x: v[1], y: v[2], width: v[3] - v[1], height: v[4] - v[2])
        // Finder measures down from the primary screen's top. AppKit measures up.
        let screens = NSScreen.screens.map { screen -> CGRect in
            let r = screen.visibleFrame
            return CGRect(x: r.minX, y: top - r.maxY, width: r.width, height: r.height).integral
        }
        guard let work = workArea(for: source, screens: screens) else { return "" }
        let pair = layout(source: source, work: work)
        func bounds(_ r: CGRect) -> String {
            "{\(Int(r.minX)), \(Int(r.minY)), \(Int(r.maxX)), \(Int(r.maxY))}"
        }
        var commands = "set bounds of createdWindow to \(bounds(pair.new))"
        if pair.original != source {
            commands += "\nset bounds of Finder window id \(v[0]) to \(bounds(pair.original))"
        }
        return commands
    }
    #endif
}
