import SwiftUI
import WebKit

struct ContentView: View {
    @EnvironmentObject private var security: AppSecurity
    @State private var reloadID = UUID()

    private var appURL: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "KERTO_WEB_APP_URL") as? String,
              let url = URL(string: raw), url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.032, blue: 0.025).ignoresSafeArea()
            if let appURL {
                StudioWebView(url: appURL, reloadID: reloadID)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                setupView
            }

            if security.isLocked {
                lockView
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var setupView: some View {
        VStack(spacing: 16) {
            Text("KERŤO").font(.system(size: 34, weight: .black, design: .rounded)).tracking(4)
                .foregroundStyle(Color(red: 0.83, green: 0.68, blue: 0.22))
            Text("Natívny iOS základ je pripravený.")
                .font(.headline).foregroundStyle(.white)
            Text("Pred spustením nastav KERTO_WEB_APP_URL na HTTPS adresu existujúceho webového štúdia. Grafické štúdio zostáva zachované a bude sa zobrazovať priamo v natívnej aplikácii.")
                .multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 28)
        }
        .padding()
    }

    private var lockView: some View {
        VStack(spacing: 18) {
            Text("KERŤO CARD").font(.title2.bold()).foregroundStyle(.white)
            Text("Aplikácia je zamknutá").foregroundStyle(.white.opacity(0.7))
            Button("Odomknúť pomocou Face ID") {
                Task { await security.authenticate() }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.83, green: 0.68, blue: 0.22))
            if let message = security.message {
                Text(message).font(.footnote).foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.96))
    }
}

private struct StudioWebView: UIViewRepresentable {
    let url: URL
    let reloadID: UUID

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.032, blue: 0.025, alpha: 1)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url == nil else { return }
        webView.load(URLRequest(url: url, timeoutInterval: 30))
    }
}
