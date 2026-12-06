import SwiftUI
import UIKit
import WebKit

private enum KertoPalette {
    static let background = Color(red: 0.035, green: 0.032, blue: 0.025)
    static let panel = Color(red: 0.09, green: 0.08, blue: 0.06)
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.22)
    static let muted = Color.white.opacity(0.62)
}

private enum KertoModule: String, CaseIterable, Identifiable {
    case cards = "Moje karty"
    case hologram = "Holographic Studio"
    case printer = "Zebra Printer"
    case assistant = "KERTO AI"
    case library = "Library"
    case security = "Security"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .cards: return "creditcard"
        case .hologram: return "sparkles"
        case .printer: return "printer"
        case .assistant: return "waveform"
        case .library: return "square.grid.2x2"
        case .security: return "lock.shield"
        }
    }

    var subtitle: String {
        switch self {
        case .cards: return "Profily, členské a klubové karty"
        case .hologram: return "Vrstvy, fólie, masky a efekty"
        case .printer: return "Tlačové profily a Zebra ZC300"
        case .assistant: return "Textový a hlasový pomocník"
        case .library: return "Šablóny, projekty a materiály"
        case .security: return "Face ID a ochrana aplikácie"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var security: AppSecurity
    @State private var showingNFCReader = false

    var body: some View {
        ZStack {
            KertoPalette.background.ignoresSafeArea()
            NavigationStack {
                KertoHomeView(showingNFCReader: $showingNFCReader)
            }
            .tint(KertoPalette.gold)

            if security.isLocked {
                lockView
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .sheet(isPresented: $showingNFCReader) {
            NFCReaderView()
        }
        .animation(.easeInOut(duration: 0.2), value: security.isLocked)
        .preferredColorScheme(.dark)
    }

    private var lockView: some View {
        VStack(spacing: 18) {
            Text("KERTO CARD")
                .font(.system(size: 27, weight: .black, design: .rounded))
                .tracking(2)
                .foregroundStyle(KertoPalette.gold)
            Image(systemName: "lock.fill")
                .font(.system(size: 34))
                .foregroundStyle(KertoPalette.gold)
            Text("Aplikácia je zamknutá")
                .foregroundStyle(.white.opacity(0.75))
            Button("Odomknúť pomocou Face ID alebo kódu") {
                Task { await security.authenticate() }
            }
            .buttonStyle(.borderedProminent)
            .tint(KertoPalette.gold)
            if let message = security.message {
                Text(message).font(.footnote).foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.98))
    }
}

private struct KertoHomeView: View {
    @Binding var showingNFCReader: Bool

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                studioEntry
                Text("PRACOVNÝ PRIESTOR")
                    .font(.caption.weight(.bold))
                    .tracking(1.8)
                    .foregroundStyle(KertoPalette.gold)
                LazyVGrid(columns: columns, spacing: 12) {
                    Button {
                        showingNFCReader = true
                    } label: {
                        ModuleTile(title: "Scan & NFC", subtitle: "Čítanie kompatibilných NFC štítkov", symbol: "wave.3.right")
                    }
                    .buttonStyle(.plain)

                    ForEach(KertoModule.allCases) { module in
                        NavigationLink {
                            KertoModuleView(module: module)
                        } label: {
                            ModuleTile(title: module.rawValue, subtitle: module.subtitle, symbol: module.symbol)
                        }
                        .buttonStyle(.plain)
                    }
                }
                footer
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .background(KertoPalette.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("KERTO")
                    .font(.system(size: 31, weight: .black, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(KertoPalette.gold)
                Text("CARD  •  CREATIVE WORKSPACE")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.7)
                    .foregroundStyle(KertoPalette.muted)
            }
            Spacer()
            Image(systemName: "circle.hexagongrid.fill")
                .font(.system(size: 29))
                .foregroundStyle(KertoPalette.gold)
                .padding(12)
                .overlay(Circle().stroke(KertoPalette.gold.opacity(0.35), lineWidth: 1))
        }
        .padding(.vertical, 8)
    }

    private var studioEntry: some View {
        NavigationLink {
            KertoStudioView()
        } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: [Color(red: 0.24, green: 0.19, blue: 0.08), KertoPalette.panel, .black], startPoint: .topLeading, endPoint: .bottomTrailing))
                VStack(alignment: .leading, spacing: 9) {
                    Image(systemName: "rectangle.on.rectangle.angled")
                        .font(.system(size: 27, weight: .medium))
                        .foregroundStyle(KertoPalette.gold)
                    Text("OTVORIŤ GRAFICKÉ ŠTÚDIO")
                        .font(.caption.weight(.bold))
                        .tracking(1.3)
                        .foregroundStyle(KertoPalette.gold)
                    Text("Navrhuj. Upravuj. Vytváraj.")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Pokračuj v existujúcom KERTO editore")
                        .font(.footnote)
                        .foregroundStyle(KertoPalette.muted)
                }
                .padding(20)
                Image(systemName: "arrow.up.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(KertoPalette.gold)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(20)
            }
            .frame(height: 184)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(KertoPalette.gold.opacity(0.38), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("KERTO CARD")
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(KertoPalette.gold)
            Text("Natívny základ aplikácie. Niektoré moduly sa budú pripájať postupne; ich stav je označený priamo v aplikácii.")
                .font(.caption)
                .foregroundStyle(KertoPalette.muted)
        }
        .padding(.top, 5)
    }
}

private struct ModuleTile: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 23, weight: .medium))
                .foregroundStyle(KertoPalette.gold)
                .frame(height: 28)
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(KertoPalette.muted)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .padding(14)
        .background(KertoPalette.panel, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.08), lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 17))
    }
}

private struct KertoStudioView: View {
    private var appURL: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "KERTO_WEB_APP_URL") as? String,
              let url = URL(string: raw), url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    var body: some View {
        Group {
            if let appURL {
                StudioWebView(url: appURL)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                ContentUnavailableView("Štúdio nie je nakonfigurované", systemImage: "globe", description: Text("Nastav HTTPS adresu existujúceho KERTO webového štúdia v KERTO_WEB_APP_URL."))
            }
        }
        .background(KertoPalette.background)
        .navigationTitle("KERTO Studio")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct KertoModuleView: View {
    let module: KertoModule

    var body: some View {
        Group {
            if module == .hologram {
                HolographicStudioView()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Image(systemName: module.symbol)
                            .font(.system(size: 42))
                            .foregroundStyle(KertoPalette.gold)
                        Text(module.rawValue)
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                        Text(module.subtitle)
                            .font(.headline)
                            .foregroundStyle(KertoPalette.muted)
                        Text(description)
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.82))
                        Label("Modul je zaradený do natívnej architektúry. Funkcie sa budú dopĺňať a testovať po jednotlivých krokoch.", systemImage: "hammer")
                            .font(.footnote)
                            .foregroundStyle(KertoPalette.gold)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(KertoPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(20)
                }
                .background(KertoPalette.background)
            }
        }
        .navigationTitle(module.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var description: String {
        switch module {
        case .cards:
            return "Miesto pre správu vlastných návrhov a členských kariet, ich náhľady, údaje, verzie a exporty. Ďalší krok bude lokálny katalóg projektov a kariet."
        case .hologram:
            return "Samostatné vrstvy fólií a vizuálnych holografických efektov s maskami, transformáciami a nedestruktívnou úpravou. Digitálny efekt sám osebe nie je fyzickým bezpečnostným hologramom."
        case .printer:
            return "Príprava tlačových úloh, rozmerov PVC kariet a profilov tlačiarne. Sieťová tlač na Zebra ZC300 sa doplní po overení konkrétneho modelu, konfigurácie a podporovaného protokolu."
        case .assistant:
            return "Jedno KERTO AI rozhranie pre text a hlas. Produkčné AI pripojenie, rozpoznávanie reči a hlasový most do natívnej aplikácie ešte treba implementovať."
        case .library:
            return "Knižnica šablón, grafických prvkov, materiálov a uložených projektov. Zachováme kompatibilitu s existujúcim webovým štúdiom."
        case .security:
            return "Natívne zamknutie aplikácie používa systémové overenie Face ID alebo kód zariadenia. Opätovné overenie sa vyžaduje po piatich minútach na pozadí."
        }
    }
}

private struct StudioWebView: UIViewRepresentable {
    let url: URL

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
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url == nil else { return }
        webView.load(URLRequest(url: url, timeoutInterval: 30))
    }
}
