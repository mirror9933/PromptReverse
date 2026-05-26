import SwiftUI

struct ToastModifier: ViewModifier {
    let message: String?
    let isError: Bool

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let message = message {
                Text(message)
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(isError ? Color.red.opacity(0.85) : Color.green.opacity(0.85))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

extension View {
    func toast(message: String?, isError: Bool = true) -> some View {
        modifier(ToastModifier(message: message, isError: isError))
    }
}
