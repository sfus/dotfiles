// hide-notifications: one key for the macOS notification alerts.
//
//   - Notification Center is open        -> close it
//   - alerts are on screen               -> drag the top stack to the right,
//                                           which hides it the way a swipe
//                                           does (it stays in Notification
//                                           Center)
//   - neither                            -> open Notification Center
//
// Notification Center is opened and closed by pressing the clock in the menu
// bar. A synthesized two-finger scroll is not accepted as a swipe, so the
// alert is hidden with a mouse drag instead.
//
// Build: swiftc -O -o hide-notifications hide-notifications.swift
// Usage: hide-notifications [--dry-run]
import ApplicationServices
import Cocoa

func attr(_ el: AXUIElement, _ name: String) -> AnyObject? {
    var value: AnyObject?
    guard AXUIElementCopyAttributeValue(el, name as CFString, &value) == .success else { return nil }
    return value
}

func children(_ el: AXUIElement) -> [AXUIElement] {
    (attr(el, kAXChildrenAttribute) as? [AXUIElement]) ?? []
}

// Depth-first search; the first match is the topmost element on screen.
func find(_ el: AXUIElement, depth: Int = 0, _ match: (AXUIElement) -> Bool) -> AXUIElement? {
    if depth > 12 { return nil }
    if match(el) { return el }
    for child in children(el) {
        if let found = find(child, depth: depth + 1, match) { return found }
    }
    return nil
}

func frame(of el: AXUIElement) -> CGRect? {
    guard let p = attr(el, kAXPositionAttribute), let s = attr(el, kAXSizeAttribute) else { return nil }
    var point = CGPoint.zero
    var size = CGSize.zero
    AXValueGetValue(p as! AXValue, .cgPoint, &point)
    AXValueGetValue(s as! AXValue, .cgSize, &size)
    return CGRect(origin: point, size: size)
}

func app(_ bundleID: String) -> AXUIElement? {
    guard let running = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first
    else { return nil }
    return AXUIElementCreateApplication(running.processIdentifier)
}

// Alerts and the opened Notification Center both live in the single
// AXSystemDialog window; the other windows are desktop widgets.
func notificationWindow() -> AXUIElement? {
    guard let nc = app("com.apple.notificationcenterui") else { return nil }
    return ((attr(nc, kAXWindowsAttribute) as? [AXUIElement]) ?? []).first {
        (attr($0, kAXSubroleAttribute) as? String) == "AXSystemDialog"
    }
}

// Only the opened Notification Center shows the "Edit Widgets" button.
func isCenterOpen(_ window: AXUIElement) -> Bool {
    find(window) { (attr($0, kAXIdentifierAttribute) as? String) == "widget-editor-button" } != nil
}

// AXNotificationCenterAlert, ...AlertStack, ...BannerStack and so on.
func topAlertFrame(_ window: AXUIElement) -> CGRect? {
    let alert = find(window) {
        ((attr($0, kAXSubroleAttribute) as? String) ?? "").hasPrefix("AXNotificationCenter")
    }
    return alert.flatMap(frame(of:))
}

func pressClock() {
    guard let cc = app("com.apple.controlcenter"),
          let clock = find(cc, {
              (attr($0, kAXIdentifierAttribute) as? String) == "com.apple.menuextra.clock"
          })
    else {
        FileHandle.standardError.write("hide-notifications: clock menu item not found\n".data(using: .utf8)!)
        exit(1)
    }
    AXUIElementPerformAction(clock, kAXPressAction as CFString)
}

func postMouse(_ type: CGEventType, _ point: CGPoint) {
    CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .left)?
        .post(tap: .cghidEventTap)
}

// Drag far enough that it is not taken as a click, which would open the app.
func dragRight(from start: CGPoint) {
    let saved = CGEvent(source: nil)?.location ?? start
    postMouse(.mouseMoved, start)
    usleep(150_000)
    postMouse(.leftMouseDown, start)
    usleep(50_000)
    for i in 1...20 {
        postMouse(.leftMouseDragged, CGPoint(x: start.x + Double(i) * 20, y: start.y))
        usleep(10_000)
    }
    let end = CGPoint(x: start.x + 400, y: start.y)
    postMouse(.leftMouseDragged, end)
    usleep(30_000)
    postMouse(.leftMouseUp, end)
    usleep(100_000)
    CGWarpMouseCursorPosition(saved)
}

let dryRun = CommandLine.arguments.contains("--dry-run")
let window = notificationWindow()

if let w = window, isCenterOpen(w) {
    print("close Notification Center")
    if !dryRun { pressClock() }
} else if let w = window, let f = topAlertFrame(w) {
    print("hide alert at \(f)")
    if !dryRun { dragRight(from: CGPoint(x: f.midX, y: f.midY)) }
} else {
    print("open Notification Center")
    if !dryRun { pressClock() }
}
