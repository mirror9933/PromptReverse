import AppKit

enum TextInputKeyCommand: Equatable {
    case delete
    case cut
    case copy
    case paste
    case selectAll

    init?(event: NSEvent) {
        self.init(keyCode: event.keyCode, modifierFlags: event.modifierFlags)
    }

    init?(keyCode: UInt16, modifierFlags: NSEvent.ModifierFlags) {
        if keyCode == 51 || keyCode == 117 {
            self = .delete
            return
        }

        var flags = modifierFlags.intersection(.deviceIndependentFlagsMask)
        flags.remove(.capsLock)
        guard flags == .command else { return nil }

        switch keyCode {
        case 0:
            self = .selectAll
        case 7:
            self = .cut
        case 8:
            self = .copy
        case 9:
            self = .paste
        default:
            return nil
        }
    }
}

final class TextInputCommandRouter {
    private var monitor: Any?

    func install() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard NSApp.keyWindow?.level == .floating else {
                return event
            }
            guard let command = TextInputKeyCommand(event: event),
                  let text = Self.activeText() else {
                return event
            }
            Self.perform(command, event: event, in: text)
            return nil
        }
    }

    deinit {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    static func activeText() -> NSText? {
        guard let window = NSApp.keyWindow,
              let responder = window.firstResponder else { return nil }
        if let text = responder as? NSText {
            guard text.window === window else { return nil }
            return text
        }
        if let textField = responder as? NSTextField,
           let editor = textField.currentEditor() {
            guard editor.window === window else { return nil }
            return editor
        }
        return nil
    }

    static func perform(_ command: TextInputKeyCommand, event: NSEvent, in text: NSText) {
        switch command {
        case .delete:
            text.keyDown(with: event)
        case .cut:
            text.cut(nil)
        case .copy:
            text.copy(nil)
        case .paste:
            text.paste(nil)
        case .selectAll:
            text.selectAll(nil)
        }
    }
}
