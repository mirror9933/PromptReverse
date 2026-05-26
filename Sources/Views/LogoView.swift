import AppKit
import SwiftUI
import WebKit

struct LogoView: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView {
        let svg = """
        <svg width="28" height="28" viewBox="0 0 1024 1024" xmlns="http://www.w3.org/2000/svg">
        <path d="M674.5 231.6l101.5 56.9-56.9-101.6 57-101.6-101.5 56.9-101.6-56.9 56.9 101.6-56.9 101.6 101.5-56.9zM186.9 629.8l-101.6-56.9 56.9 101.6-57 101.5 101.6-56.9 101.6 56.9-56.9-101.6 56.9-101.5-101.6 56.8zM85.3 85.3l56.9 101.6-56.9 101.6 101.6-56.9 101.5 56.9-56.8-101.6L288.5 85.3l-101.6 56.9-101.5-56.9zm352 438l-99.2-99.2 86.2-86.2 99.1 99.3-86.1 86.1m-42-223.1l-95.1 95.1a40.4 40.4 0 0 0 0 57.3l474.3 474.1a40.5 40.5 0 0 0 57.3 0l94.9-95.1a40.4 40.4 0 0 0 0-57.3L452.6 300.3a40.5 40.5 0 0 0-57.3 0v0z" fill="#cccccc"/>
        </svg>
        """
        let html = """
        <html><body style="margin:0;background:transparent;display:flex;align-items:center;justify-content:center;width:28px;height:28px">\(svg)</body></html>
        """
        let webView = WKWebView()
        webView.setValue(false, forKey: "drawsBackground")
        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
