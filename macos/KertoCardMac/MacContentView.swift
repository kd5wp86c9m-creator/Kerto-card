import SwiftUI
import WebKit
import AppKit

struct MacContentView: View {
    @State private var webView: WKWebView?
    @State private var navigationDelegate: MacWebNavigationDelegate?
    @State private var isLoading = true
    @State private var loadError: String?

    private var appURL: URL {
        let raw = Bundle.main.object(forInfoDictionaryKey: "KERTO_WEB_APP_URL") as? String
            ?? "https://kd5wp86c9m-creator.github.io/Kerto-card/"
        return URL(string: raw)!
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(LinearGradient(colors: [Color(red: 1, green: 0.88, blue: 0.48), Color(red: 0.57, green: 0.36, blue: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 28, height: 28)
                        .overlay(Text("K").font(.system(size: 18, weight: .black, design: .serif)).foregroundStyle(.black))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("KERTO CARD").font(.system(size: 13, weight: .black, design: .rounded)).tracking(1.5)
                        Text("CREATIVE WORKSPACE").font(.system(size: 8, weight: .bold)).tracking(1.8).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button { webView?.goBack() } label: { Image(systemName: "chevron.left") }
                    .help("Späť")
                    .disabled(!(webView?.canGoBack ?? false))
                Button { webView?.goForward() } label: { Image(systemName: "chevron.right") }
                    .help("Dopredu")
                    .disabled(!(webView?.canGoForward ?? false))
                Button { webView?.reload() } label: { Image(systemName: "arrow.clockwise") }
                    .help("Obnoviť")
                Button { printCardStudio() } label: {
                    Label("Tlačiť kartu", systemImage: "printer.fill")
                        .labelStyle(.titleAndIcon)
                }
                .help("Otvoriť systémovú tlač na Zebra ZC300 alebo inú tlačiareň")
                .disabled(webView == nil || isLoading)
                Divider().frame(height: 20)
                Button { NSApp.keyWindow?.toggleFullScreen(nil) } label: { Image(systemName: "arrow.up.left.and.arrow.down.right") }
                    .help("Celá obrazovka")
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(Color(red: 0.055, green: 0.052, blue: 0.043))

            ZStack {
                Color.black
                if let loadError {
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark").font(.system(size: 34)).foregroundStyle(.yellow)
                        Text("KERTO CARD sa nepodarilo načítať").font(.title2.bold())
                        Text(loadError).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        Button("Skúsiť znova") { self.loadError = nil; webView?.load(URLRequest(url: appURL)) }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding(30)
                }
                if let webView {
                    WebViewContainer(webView: webView)
                } else {
                    ProgressView("Načítavam KERTO CARD…").tint(.yellow)
                }
            }
        }
        .background(Color.black)
        .onAppear {
            guard webView == nil else { return }
            let configuration = WKWebViewConfiguration()
            configuration.websiteDataStore = .default()
            configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
            let view = WKWebView(frame: .zero, configuration: configuration)
            view.setValue(false, forKey: "drawsBackground")
            view.allowsBackForwardNavigationGestures = true
            let delegate = MacWebNavigationDelegate { message in
                loadError = message
            }
            navigationDelegate = delegate
            view.navigationDelegate = delegate
            webView = view
            view.load(URLRequest(url: appURL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
        }
        .onReceive(NotificationCenter.default.publisher(for: .kertoReload)) { _ in webView?.reload() }
    }

    private func printCardStudio() {
        guard let webView else { return }
        // Uses the installed macOS printer driver. Select Zebra ZC300,
        // the CR80 card stock and duplex options in the native print dialog.
        let printInfo = NSPrintInfo.shared.copy() as! NSPrintInfo
        // CR80 card dimensions expressed in AppKit points (72 points per inch).
        // The Zebra driver must still have CR80 card stock selected.
        printInfo.paperSize = NSSize(width: 85.6 / 25.4 * 72,
                                     height: 54.0 / 25.4 * 72)
        printInfo.orientation = .landscape
        printInfo.scalingFactor = 1.0
        printInfo.horizontalPagination = .fit
        printInfo.verticalPagination = .fit
        printInfo.isHorizontallyCentered = true
        printInfo.isVerticallyCentered = true
        printInfo.leftMargin = 0
        printInfo.rightMargin = 0
        printInfo.topMargin = 0
        printInfo.bottomMargin = 0
        let operation = webView.printOperation(with: printInfo)
        operation.jobTitle = "KERTO CARD – tlač karty"
        operation.showsPrintPanel = true
        operation.showsProgressPanel = true
        operation.run()
    }

}

private struct WebViewContainer: NSViewRepresentable {
    let webView: WKWebView
    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) { }
}

private final class MacWebNavigationDelegate: NSObject, WKNavigationDelegate {
    let onFailure: (String?) -> Void
    init(onFailure: @escaping (String?) -> Void) { self.onFailure = onFailure }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        onFailure(error.localizedDescription)
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        onFailure(error.localizedDescription)
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        onFailure(nil)
    }
}
