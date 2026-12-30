import AppKit
import Carbon
import Observation

enum DragModifier: String, CaseIterable, Identifiable {
    case shift, option, control, command
    var id: Self { self }
    var title: String {
        switch self { case .shift: "⇧ Shift"; case .option: "⌥ Option"; case .control: "⌃ Control"; case .command: "⌘ Command" }
    }
    var flag: NSEvent.ModifierFlags {
        switch self { case .shift: .shift; case .option: .option; case .control: .control; case .command: .command }
    }
}

enum MoveDragShortcut: String, CaseIterable, Identifiable {
    case commandShift, command, commandOption, optionShift
    var id: Self { self }
    var title: String {
        switch self {
        case .commandShift: "⌘⇧ Command + Shift"
        case .command: "⌘ Command"
        case .commandOption: "⌘⌥ Command + Option"
        case .optionShift: "⌥⇧ Option + Shift"
        }
    }
    var symbols: String {
        switch self {
        case .commandShift: "⌘⇧"
        case .command: "⌘"
        case .commandOption: "⌘⌥"
        case .optionShift: "⌥⇧"
        }
    }
    var flags: NSEvent.ModifierFlags {
        switch self {
        case .commandShift: [.command, .shift]
        case .command: .command
        case .commandOption: [.command, .option]
        case .optionShift: [.option, .shift]
        }
    }
    func matches(_ flags: NSEvent.ModifierFlags) -> Bool {
        flags.intersection([.command, .shift, .option, .control]) == self.flags
    }
}

enum DragOutAction: String, CaseIterable, Identifiable {
    case copy, move
    var id: Self { self }
    var title: String { self == .copy ? "复制" : "移动" }
    var opposite: Self { self == .copy ? .move : .copy }
}

/// How one outbound drag should behave, fixed when the drag starts.
struct DragOutPlan: Equatable {
    var action: DragOutAction
    /// The user held the shortcut, so Finder gets no other choice.
    var isExplicit: Bool

    init(defaultAction: DragOutAction, shortcutHeld: Bool) {
        action = shortcutHeld ? defaultAction.opposite : defaultAction
        isExplicit = shortcutHeld
    }

    /// AppKit commits these operations once, when the drag starts. Many apps accept only
    /// copies, so a default move still offers one; an explicit move does not, because
    /// Finder would otherwise copy to another disk.
    var operationMask: NSDragOperation {
        switch action {
        case .copy: .copy
        case .move: isExplicit ? .move : [.move, .copy]
        }
    }

    /// Only Finder may move originals. AppKit asks again on every pointer movement and
    /// turns a copy-only answer into a held Option key, which narrows the committed
    /// operations for the current destination: a default move can only be copied, and an
    /// explicit move is refused. It cannot add operations or withdraw the copy.
    func operationMask(over target: DragOutTarget) -> NSDragOperation {
        action == .move && target == .otherApp ? .copy : operationMask
    }

    /// Ignoring modifiers would also ignore the Option key described above.
    func ignoresModifiers(over target: DragOutTarget) -> Bool {
        isExplicit && !(action == .move && target == .otherApp)
    }

    /// Copying is a normal outcome of a default move, but not of an explicit one.
    func shouldReconcile(_ operation: NSDragOperation) -> Bool {
        action == .move && (isExplicit || operation.contains(.move))
    }
}

struct HotKeyShortcut: Codable, Equatable {
    var keyCode: UInt32
    var modifiers: UInt32
    var keyLabel: String
    static let standard = Self(keyCode: 49, modifiers: UInt32(controlKey | optionKey), keyLabel: "空格")
    @MainActor var label: String {
        [(controlKey, "⌃"), (optionKey, "⌥"), (shiftKey, "⇧"), (cmdKey, "⌘")]
            .filter { modifiers & UInt32($0.0) != 0 }.map(\.1).joined() + (keyCode == 49 ? L10n.text("空格") : keyLabel)
    }
    static func carbonFlags(_ flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0
        if flags.contains(.control) { result |= UInt32(controlKey) }
        if flags.contains(.option) { result |= UInt32(optionKey) }
        if flags.contains(.shift) { result |= UInt32(shiftKey) }
        if flags.contains(.command) { result |= UInt32(cmdKey) }
        return result
    }
}

@Observable @MainActor
final class AppSettings {
    var language: AppLanguage { didSet { save() } }
    var shakeEnabled: Bool { didSet { save() } }
    var modifierEnabled: Bool { didSet { save() } }
    var notchEnabled: Bool { didSet { save() } }
    var topEdgeEnabled: Bool { didSet { save() } }
    var hotKeyEnabled: Bool { didSet { save() } }
    var menuBarEnabled: Bool { didSet { save() } }
    var automaticUpdateChecksEnabled: Bool { didSet { save() } }
    var sensitivity: ShakeSensitivity { didSet { save() } }
    var modifier: DragModifier { didSet { save() } }
    var dragOutAction: DragOutAction { didSet { save() } }
    /// Held while dragging out to use the opposite of `dragOutAction`.
    var moveShortcut: MoveDragShortcut { didSet { save() } }
    var shortcut: HotKeyShortcut { didSet { save() } }
    var excludedBundleIDs: String { didSet { save() } }
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = AppLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .system
        defaults.register(defaults: ["shakeEnabled": true, "modifierEnabled": true,
                                    "notchEnabled": true, "hotKeyEnabled": true,
                                    "menuBarEnabled": true, "automaticUpdateChecksEnabled": true])
        shakeEnabled = defaults.bool(forKey: "shakeEnabled")
        modifierEnabled = defaults.bool(forKey: "modifierEnabled")
        notchEnabled = defaults.bool(forKey: "notchEnabled")
        topEdgeEnabled = defaults.bool(forKey: "topEdgeEnabled")
        hotKeyEnabled = defaults.bool(forKey: "hotKeyEnabled")
        menuBarEnabled = defaults.bool(forKey: "menuBarEnabled")
        automaticUpdateChecksEnabled = defaults.bool(forKey: "automaticUpdateChecksEnabled")
        sensitivity = ShakeSensitivity(rawValue: defaults.string(forKey: "sensitivity") ?? "") ?? .balanced
        modifier = DragModifier(rawValue: defaults.string(forKey: "modifier") ?? "") ?? .shift
        dragOutAction = DragOutAction(rawValue: defaults.string(forKey: "dragOutAction") ?? "") ?? .copy
        moveShortcut = MoveDragShortcut(rawValue: defaults.string(forKey: "moveShortcut") ?? "") ?? .commandShift
        shortcut = defaults.data(forKey: "shortcut").flatMap { try? JSONDecoder().decode(HotKeyShortcut.self, from: $0) } ?? .standard
        excludedBundleIDs = defaults.string(forKey: "excludedBundleIDs") ?? ""
    }

    func excludes(_ bundleID: String?) -> Bool {
        guard let bundleID else { return false }
        return excludedBundleIDs.split(whereSeparator: { $0.isWhitespace || $0 == "," }).contains { $0 == bundleID }
    }

    private func save() {
        defaults.set(language.rawValue, forKey: "language")
        defaults.set(shakeEnabled, forKey: "shakeEnabled")
        defaults.set(modifierEnabled, forKey: "modifierEnabled")
        defaults.set(notchEnabled, forKey: "notchEnabled")
        defaults.set(topEdgeEnabled, forKey: "topEdgeEnabled")
        defaults.set(hotKeyEnabled, forKey: "hotKeyEnabled")
        defaults.set(menuBarEnabled, forKey: "menuBarEnabled")
        defaults.set(automaticUpdateChecksEnabled, forKey: "automaticUpdateChecksEnabled")
        defaults.set(sensitivity.rawValue, forKey: "sensitivity")
        defaults.set(modifier.rawValue, forKey: "modifier")
        defaults.set(dragOutAction.rawValue, forKey: "dragOutAction")
        defaults.set(moveShortcut.rawValue, forKey: "moveShortcut")
        defaults.set(try? JSONEncoder().encode(shortcut), forKey: "shortcut")
        defaults.set(excludedBundleIDs, forKey: "excludedBundleIDs")
        onChange?()
    }
}
