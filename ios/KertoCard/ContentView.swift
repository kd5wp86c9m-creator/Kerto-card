import SwiftUI
import UIKit
import WebKit

struct ContentView: View {
    @EnvironmentObject private var security: AppSecurity
    @State private var showingNFCReader = false
    @State private var showingCards = false
    @State private var captureMode: CaptureSheetMode?
    @State private var studioWebView: WKWebView?
    @State private var showIntro = true
    @State private var showingZebraPrinter = false
    @State private var showingHolographicStudio = false

    private var appURL: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "KERTO_WEB_APP_URL") as? String,
              let url = URL(string: raw), url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.032, blue: 0.025).ignoresSafeArea()
            if let appURL {
                StudioWebView(url: appURL, onReady: { studioWebView = $0 },
                              onNFC: { showingNFCReader = true },
                              onZebra: { showingZebraPrinter = true },
                              onHologram: { showingHolographicStudio = true },
                              onCapture: { captureMode = CaptureSheetMode(mode: .camera) },
                              onScan: { captureMode = CaptureSheetMode(mode: .scanner) })
                    .ignoresSafeArea(edges: .bottom)
            } else {
                setupView
            }

            if security.isLocked {
                lockView
                    .transition(.opacity)
                    .zIndex(10)
            } else {
                VStack {
                    Spacer()
                    HStack(spacing: 9) {
                        Spacer()
                        Button { showingCards = true } label: {
                            Label("Moje karty", systemImage: "rectangle.stack")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.03))
                                .padding(.horizontal, 15)
                                .padding(.vertical, 13)
                                .background(LinearGradient(colors: [Color(red: 0.98, green: 0.84, blue: 0.48), Color(red: 0.78, green: 0.56, blue: 0.16)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                                .overlay(Capsule().stroke(.white.opacity(0.35), lineWidth: 1))
                                .shadow(color: .black.opacity(0.35), radius: 12, y: 5)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Otvorí správu uložených kartových projektov")

                        Button { showingNFCReader = true } label: {
                            Label("NFC čítačka", systemImage: "wave.3.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.03))
                                .padding(.horizontal, 15)
                                .padding(.vertical, 13)
                                .background(LinearGradient(colors: [Color(red: 0.98, green: 0.84, blue: 0.48), Color(red: 0.78, green: 0.56, blue: 0.16)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                                .overlay(Capsule().stroke(.white.opacity(0.35), lineWidth: 1))
                                .shadow(color: .black.opacity(0.35), radius: 12, y: 5)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Otvorí natívnu NFC čítačku iPhonu")
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 28)
                }
                .zIndex(5)
            }
        }
        .overlay {
            if showIntro { KertoIntroView().transition(.opacity).zIndex(20) }
        }
        .task {
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            withAnimation(.easeInOut(duration: 0.8)) { showIntro = false }
        }
        .animation(.easeInOut(duration: 0.2), value: security.isLocked)
        .preferredColorScheme(.dark)
        .sheet(item: $captureMode) { capture in
            CaptureImportView(mode: capture.mode, onImport: importIntoStudio)
        }
        .sheet(isPresented: $showingNFCReader) {
            NFCReaderView()
        }
        .sheet(isPresented: $showingCards) {
            NavigationStack { KertoCardsView() }
        }
        .sheet(isPresented: $showingZebraPrinter) {
            ZebraPrinterView()
        }
        .sheet(isPresented: $showingHolographicStudio) {
            NavigationStack { HolographicStudioView() }
        }
    }

    private func importIntoStudio(_ image: UIImage) {
        guard let webView = studioWebView, let data = image.jpegData(compressionQuality: 0.88) else { return }
        let base64 = data.base64EncodedString()
        let script = """
        (() => {
          const input = document.getElementById('logoImage');
          if (!input) return 'missing-input';
          const bytes = Uint8Array.from(atob('\(base64)'), c => c.charCodeAt(0));
          const file = new File([bytes], 'kerto-capture.jpg', {type:'image/jpeg'});
          const transfer = new DataTransfer();
          transfer.items.add(file);
          input.files = transfer.files;
          input.dispatchEvent(new Event('change', {bubbles:true}));
          return 'imported';
        })()
        """
        webView.evaluateJavaScript(script, completionHandler: nil)
    }

    private var setupView: some View {
        VStack(spacing: 16) {
            Text("KERŤO").font(.system(size: 34, weight: .black, design: .rounded)).tracking(4)
                .foregroundStyle(Color(red: 0.83, green: 0.68, blue: 0.22))
            Text("Natívny iOS základ je pripravený.")
                .font(.headline).foregroundStyle(.white)
            Text("Pred spustením nastav KERTO_WEB_APP_URL na HTTPS adresu existujúceho webového štúdia. Grafické štúdio zostáva zachované a zobrazí sa priamo v natívnej aplikácii.")
                .multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 28)
        }
        .padding()
    }

    private var lockView: some View {
        VStack(spacing: 18) {
            Text("KERŤO CARD").font(.title2.bold()).foregroundStyle(.white)
            Text("Aplikácia je zamknutá").foregroundStyle(.white.opacity(0.7))
            Button("Odomknúť pomocou Face ID alebo kódu") {
                Task { await security.authenticate() }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.83, green: 0.68, blue: 0.22))
            if let message = security.message {
                Text(message).font(.footnote).foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.97))
    }
}

private struct CaptureSheetMode: Identifiable {
    let id = UUID()
    let mode: CaptureImportView.Mode
}

private struct StudioWebView: UIViewRepresentable {
    let url: URL
    let onReady: (WKWebView) -> Void
    let onNFC: () -> Void
    let onZebra: () -> Void
    let onHologram: () -> Void
    let onCapture: () -> Void
    let onScan: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onNFC: onNFC, onZebra: onZebra, onHologram: onHologram, onCapture: onCapture, onScan: onScan)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.userContentController.add(context.coordinator, name: "kertoNative")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.032, blue: 0.025, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30))
        DispatchQueue.main.async { onReady(webView) }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url == nil else { return }
        webView.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30))
    }

    final class Coordinator: NSObject, WKScriptMessageHandler {
        let onNFC: () -> Void
        let onZebra: () -> Void
        let onHologram: () -> Void
        let onCapture: () -> Void
        let onScan: () -> Void

        init(onNFC: @escaping () -> Void, onZebra: @escaping () -> Void,
             onHologram: @escaping () -> Void, onCapture: @escaping () -> Void, onScan: @escaping () -> Void) {
            self.onNFC = onNFC
            self.onZebra = onZebra
            self.onHologram = onHologram
            self.onCapture = onCapture
            self.onScan = onScan
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            DispatchQueue.main.async {
                switch message.body as? String {
                case "nfc": self.onNFC()
                case "zebra": self.onZebra()
                case "hologram": self.onHologram()
                case "capture": self.onCapture()
                case "scan": self.onScan()
                default: break
                }
            }
        }
    }
}

private struct KertoIntroView: View {
 @State private var glow = false
 @State private var float = false
 private let gold = Color(red: 0.91, green: 0.73, blue: 0.30)
 var body: some View {
  ZStack {
   LinearGradient(colors:[Color(red:0.035,green:0.032,blue:0.025),.black,Color(red:0.12,green:0.085,blue:0.025)],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea()
   Circle().fill(gold.opacity(glow ? 0.18 : 0.06)).frame(width:290,height:290).blur(radius:75).offset(y:float ? -18 : 18)
   VStack(spacing:18) {
    ZStack {
     RoundedRectangle(cornerRadius:25).fill(LinearGradient(colors:[Color.white.opacity(0.18),gold.opacity(0.18),.black],startPoint:.topLeading,endPoint:.bottomTrailing)).frame(width:112,height:78).overlay(RoundedRectangle(cornerRadius:25).stroke(gold.opacity(0.85),lineWidth:1.4)).shadow(color:gold.opacity(glow ? 0.55 : 0.18),radius:glow ? 28 : 12).rotation3DEffect(.degrees(float ? -13 : 13),axis:(x:1,y:0.7,z:0))
     Text("K").font(.system(size:48,weight:.black,design:.serif)).foregroundStyle(LinearGradient(colors:[.white,gold,Color(red:0.57,green:0.36,blue:0.08)],startPoint:.top,endPoint:.bottom)).shadow(color:gold.opacity(0.6),radius:10)
    }
    VStack(spacing:7) {
     Text("KERTO CARD").font(.system(size:28,weight:.black,design:.rounded)).tracking(4).foregroundStyle(LinearGradient(colors:[.white,gold,Color(red:0.65,green:0.43,blue:0.12)],startPoint:.topLeading,endPoint:.bottomTrailing))
     Text("Kerto by Roland").font(.system(size:13,weight:.medium,design:.rounded)).tracking(2.4).foregroundStyle(gold.opacity(0.88))
    }
   }.offset(y:float ? -5 : 5)
  }.onAppear { withAnimation(.easeInOut(duration:1.5).repeatForever(autoreverses:true)) { glow=true; float=true } }.accessibilityElement(children:.combine).accessibilityLabel("KERTO CARD. Kerto by Roland")
 }
}
