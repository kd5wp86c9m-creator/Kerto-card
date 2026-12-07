import SwiftUI
import UIKit
import WebKit

struct ContentView: View {
    @EnvironmentObject private var security: AppSecurity
    @State private var showingNFCReader = false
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
                StudioWebView(url: appURL, onReady: { studioWebView = $0 })
                    .ignoresSafeArea(edges: .bottom)
            } else {
                setupView
            }

            if security.isLocked {
                lockView
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .overlay(alignment: .topTrailing) {
            if !security.isLocked {
                Button {
                    showingNFCReader = true
                } label: {
                    Image(systemName: "wave.3.right")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color(red: 0.83, green: 0.68, blue: 0.22))
                        .padding(12)
                        .background(.black.opacity(0.82), in: Circle())
                        .overlay(Circle().stroke(Color(red: 0.83, green: 0.68, blue: 0.22).opacity(0.55), lineWidth: 1))
                }
                .accessibilityLabel("Otvoriť NFC čítačku")
                .padding(.top, 8)
                .padding(.trailing, 14)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if !security.isLocked {
                VStack(alignment: .leading, spacing: 8) {
                    Button { showingHolographicStudio = true } label: {
                        Label("Holographic Studio", systemImage: "sparkles")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color(red: 0.91, green: 0.73, blue: 0.30))
                            .padding(.horizontal, 14).padding(.vertical, 11)
                            .background(.black.opacity(0.90), in: Capsule())
                            .overlay(Capsule().stroke(Color(red: 0.83, green: 0.68, blue: 0.22).opacity(0.55), lineWidth: 1))
                    }
                    Button { showingZebraPrinter = true } label: {
                        Label("Zebra ZC300", systemImage: "printer")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(red: 0.91, green: 0.73, blue: 0.30))
                            .padding(.horizontal, 14).padding(.vertical, 12)
                            .background(.black.opacity(0.88), in: Capsule())
                            .overlay(Capsule().stroke(Color(red: 0.83, green: 0.68, blue: 0.22).opacity(0.55), lineWidth: 1))
                    }
                }
                .padding(.leading, 16).padding(.bottom, 28)
            }
        }
        .sheet(isPresented: $showingHolographicStudio) {
            NavigationStack { HolographicStudioView() }
        }
        .sheet(isPresented: $showingZebraPrinter) { ZebraPrinterView() }
        .overlay(alignment: .bottomTrailing) {
            if !security.isLocked {
                Menu {
                    Button { captureMode = CaptureSheetMode(mode: .camera) } label: { Label("Odfotiť kartu", systemImage: "camera") }
                    Button { captureMode = CaptureSheetMode(mode: .scanner) } label: { Label("Skenovať kartu alebo dokument", systemImage: "doc.viewfinder") }
                } label: {
                    Label("Zachytiť", systemImage: "camera.viewfinder")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16).padding(.vertical, 13)
                        .background(Color(red: 0.83, green: 0.68, blue: 0.22), in: Capsule())
                }
                .padding(.trailing, 16).padding(.bottom, 28)
            }
        }
        .sheet(item: $captureMode) { item in
            CaptureImportView(mode: item.mode) { image in importIntoStudio(image) }
        }
        .sheet(isPresented: $showingNFCReader) {
            NFCReaderView()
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

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.032, blue: 0.025, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
        DispatchQueue.main.async { onReady(webView) }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url == nil else { return }
        webView.load(URLRequest(url: url, timeoutInterval: 30))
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
