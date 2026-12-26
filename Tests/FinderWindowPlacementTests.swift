// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum FinderWindowPlacementTests {
    static func run(_ suite: TestSuite) {
        let display = CGRect(x: 0, y: 33, width: 1512, height: 852)
        let left = CGRect(x: -1513, y: -100, width: 1513, height: 920)
        func window(_ x: Int, width: Int) -> CGRect {
            CGRect(x: x, y: 130, width: width, height: 480)
        }
        for (x, width, target) in [(40, 650, window(690, width: 650)),
                                   (820, 650, window(170, width: 650)),
                                   (60, 920, window(980, width: 532)),
                                   (512, 500, window(1012, width: 500))] {
            let source = window(x, width: width)
            let pair = FinderWindowPlacement.layout(source: source, work: display)
            suite.expect(pair.original == source && pair.new == target, "preserve original at x=\(x) and align adjacent edges")
        }
        let pair = FinderWindowPlacement.layout(source: window(-1350, width: 920), work: left)
        suite.expect(pair.original.maxX == pair.new.minX && pair.original.minX == left.minX
                     && pair.new.maxX == left.maxX && pair.new.height == pair.original.height,
                     "split an odd-width secondary display without gaps")
        let crossing = window(-600, width: 800)
        suite.expect(FinderWindowPlacement.workArea(for: crossing, screens: [display, left]) == left,
                     "choose the screen with greater overlap")
        for screen in [window(0, width: 999), window(3000, width: 1200)] {
            suite.expect(FinderWindowPlacement.workArea(for: window(0, width: 600), screens: [screen]) == nil,
                         "skip narrow or disconnected displays")
        }
        let tall = FinderWindowPlacement.layout(source: CGRect(x: 0, y: -30, width: 1200, height: 1100), work: display)
        suite.expect(display.contains(tall.original) && display.contains(tall.new),
                     "respect Dock and menu bar on split")
    }
}
