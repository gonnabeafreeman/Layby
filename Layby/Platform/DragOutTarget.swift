import AppKit

/// Where an outbound drag currently hovers. AppKit never names the destination, so it
/// is derived from the window under the pointer.
enum DragOutTarget: Equatable {
    case finder, otherApp
    /// No owner could be determined; treated like Finder so a lookup failure never blocks a move.
    case unknown

    init(bundleIdentifier: String?) {
        switch bundleIdentifier {
        case "com.apple.finder": self = .finder
        case nil: self = .unknown
        default: self = .otherApp
        }
    }

    /// The desktop counts as Finder because Finder owns its window.
    @MainActor static func current(at point: NSPoint = NSEvent.mouseLocation) -> Self {
        var number = 0
        // Skip Layby's own windows, including the images that follow the pointer.
        for _ in 0..<8 {
            number = NSWindow.windowNumber(at: point, belowWindowWithWindowNumber: number)
            guard number > 0,
                  let info = (CGWindowListCopyWindowInfo([.optionIncludingWindow], CGWindowID(number)) as? [[String: Any]])?.first,
                  let owner = info[kCGWindowOwnerPID as String] as? pid_t else { return .unknown }
            if owner == ProcessInfo.processInfo.processIdentifier { continue }
            return Self(bundleIdentifier: NSRunningApplication(processIdentifier: owner)?.bundleIdentifier)
        }
        return .unknown
    }
}
