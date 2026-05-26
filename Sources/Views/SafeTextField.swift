import AppKit
import SwiftUI

struct SafeTextField: NSViewRepresentable {
    var placeholder: String = ""
    @Binding var text: String
    var isSecure = false
    var font: NSFont = .systemFont(ofSize: NSFont.systemFontSize)
    var alignment: NSTextAlignment = .natural
    var onCommit: (() -> Void)?

    func makeNSView(context: Context) -> NSTextField {
        let field: NSTextField
        if isSecure {
            field = NSSecureTextField()
        } else {
            field = NSTextField()
        }

        field.delegate = context.coordinator
        field.placeholderString = placeholder
        field.stringValue = text
        field.font = font
        field.alignment = alignment
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.wantsLayer = true
        field.layer?.cornerRadius = 5
        field.layer?.borderWidth = 0.5
        field.layer?.borderColor = NSColor.tertiaryLabelColor.cgColor
        field.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        field.target = context.coordinator
        field.action = #selector(Coordinator.commit(_:))

        context.coordinator.field = field

        return field
    }

    func updateNSView(_ nsView: NSTextField, context: Context) {
        context.coordinator.textBinding = $text

        if !context.coordinator.isEditing, nsView.stringValue != text {
            nsView.stringValue = text
        }

        nsView.placeholderString = placeholder
        nsView.font = font
        nsView.alignment = alignment
        nsView.isBordered = false
        nsView.drawsBackground = false
        if let layer = nsView.layer {
            layer.cornerRadius = 5
            layer.borderWidth = 0.5
            layer.borderColor = NSColor.tertiaryLabelColor.cgColor
            layer.backgroundColor = NSColor.controlBackgroundColor.cgColor
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onCommit: onCommit)
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var textBinding: Binding<String>?
        var isEditing = false
        weak var field: NSTextField?
        private let onCommit: (() -> Void)?

        init(onCommit: (() -> Void)?) {
            self.onCommit = onCommit
        }

        // MARK: - NSTextFieldDelegate

        func controlTextDidChange(_ obj: Notification) {
            guard let tf = obj.object as? NSTextField else { return }
            textBinding?.wrappedValue = tf.stringValue
        }

        func controlTextDidBeginEditing(_ obj: Notification) {
            isEditing = true
        }

        func controlTextDidEndEditing(_ obj: Notification) {
            isEditing = false
            guard let tf = obj.object as? NSTextField else { return }
            textBinding?.wrappedValue = tf.stringValue
            onCommit?()
        }

        @objc func commit(_ sender: NSTextField) {
            textBinding?.wrappedValue = sender.stringValue
            onCommit?()
        }
    }
}
