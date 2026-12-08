import SwiftUI
import Network

@MainActor
private final class ZebraConnectionProbe: ObservableObject {
    @Published private(set) var status = "Zatiaľ nepripojená"
    @Published private(set) var isConnecting = false
    @Published private(set) var isConnected = false

    private var connection: NWConnection?
    private var activeCheck = UUID()
    private var timeoutTask: Task<Void, Never>?

    func connect(address: String) {
        let host = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !host.isEmpty else {
            status = "Zadaj IP adresu tlačiarne."
            return
        }
        guard let port = NWEndpoint.Port(rawValue: 9100) else {
            status = "Neplatný port."
            return
        }

        disconnect()
        let checkID = UUID()
        activeCheck = checkID
        isConnecting = true
        status = "Pripájam sa k \(host):9100…"

        let candidate = NWConnection(host: NWEndpoint.Host(host), port: port, using: .tcp)
        connection = candidate
        candidate.stateUpdateHandler = { [weak self] state in
            Task { @MainActor [weak self] in
                guard let self, self.activeCheck == checkID else { return }
                switch state {
                case .ready:
                    self.timeoutTask?.cancel()
                    self.timeoutTask = nil
                    self.isConnecting = false
                    self.isConnected = true
                    self.status = "Sieťové spojenie so ZC300 je aktívne (TCP 9100)."
                case .failed(let error):
                    self.timeoutTask?.cancel()
                    self.timeoutTask = nil
                    self.isConnecting = false
                    self.isConnected = false
                    self.status = "Pripojenie zlyhalo: \(error.localizedDescription)"
                    candidate.cancel()
                    self.connection = nil
                case .waiting(let error):
                    self.status = "Čakám na tlačiareň: \(error.localizedDescription)"
                case .cancelled:
                    self.isConnecting = false
                    self.isConnected = false
                default:
                    break
                }
            }
        }
        candidate.start(queue: .global(qos: .userInitiated))

        timeoutTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            guard !Task.isCancelled else { return }
            guard let self, self.activeCheck == checkID, self.isConnecting else { return }
            self.status = "Časový limit. Skontroluj IP adresu a Wi‑Fi/LAN."
            self.disconnect()
        }
    }

    func disconnect() {
        activeCheck = UUID()
        timeoutTask?.cancel()
        timeoutTask = nil
        connection?.stateUpdateHandler = nil
        connection?.cancel()
        connection = nil
        isConnecting = false
        isConnected = false
        if !status.hasPrefix("Pripojenie zlyhalo") && !status.hasPrefix("Časový limit") {
            status = "Tlačiareň je odpojená."
        }
    }
}

struct ZebraPrinterView: View {
    @AppStorage("kerto_zebra_host") private var printerHost = ""
    @StateObject private var probe = ZebraConnectionProbe()

    private let gold = Color(red: 0.83, green: 0.68, blue: 0.22)
    private let panel = Color(red: 0.09, green: 0.08, blue: 0.06)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                VStack(alignment: .leading, spacing: 12) {
                    Label("PRIPOJENIE TLAČIARNE", systemImage: "network")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(gold)

                    HStack(spacing: 9) {
                        Circle()
                            .fill(probe.isConnected ? .green : (probe.isConnecting ? .orange : .gray))
                            .frame(width: 9, height: 9)
                        Text(probe.isConnected ? "ZC300 pripojená" : (probe.isConnecting ? "Pripájam…" : "Nepripojená"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(probe.isConnected ? .green : .white.opacity(0.8))
                    }

                    TextField("IP adresa ZC300, napr. 192.168.1.50", text: $printerHost)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                        .padding(13)
                        .background(.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 11))
                        .overlay(RoundedRectangle(cornerRadius: 11).stroke(gold.opacity(0.35), lineWidth: 1))
                        .disabled(probe.isConnected || probe.isConnecting)

                    Button {
                        if probe.isConnected {
                            probe.disconnect()
                        } else {
                            probe.connect(address: printerHost)
                        }
                    } label: {
                        HStack {
                            if probe.isConnecting {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: probe.isConnected ? "wifi.slash" : "wifi")
                            }
                            Text(probe.isConnected ? "Odpojiť tlačiareň" : (probe.isConnecting ? "Pripájam…" : "Pripojiť k ZC300"))
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(probe.isConnected ? .red : gold)
                    .disabled(probe.isConnecting)

                    Text(probe.status)
                        .font(.footnote)
                        .foregroundStyle(probe.isConnected ? .green : .white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .background(panel, in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(gold.opacity(0.25), lineWidth: 1))

                VStack(alignment: .leading, spacing: 12) {
                    Label("TLAČOVÝ PROFIL KERTO", systemImage: "creditcard")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(gold)

                    specification("Formát karty", "CR80 / 85,60 × 53,98 mm")
                    specification("Obrazový raster", "1006 × 640 px")
                    specification("Rozlíšenie", "300 dpi")
                    specification("Strany", "Predná a zadná – duplex")
                    specification("Kódovanie", "MIFARE/NFC – podľa osadeného enkodéra a podporovaného rozhrania")
                }
                .padding(16)
                .background(panel, in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(gold.opacity(0.25), lineWidth: 1))

                VStack(alignment: .leading, spacing: 9) {
                    Label("DÔLEŽITÉ ROZLÍŠENIE", systemImage: "info.circle")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(gold)
                    Text("Pripojenie udržiava sieťový TCP kanál na porte 9100 a potvrdzuje dostupnosť služby tlačiarne. Samo osebe ešte nepotvrdzuje pripravenosť tlače. Táto verzia zatiaľ neposiela tlačové dáta, nenastavuje ribbon ani nekóduje MIFARE. Na skutočnú tlač PVC kariet treba integrovať a otestovať kompatibilný Zebra Card Printer SDK alebo podporovaný tlačový mostík.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.76))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.orange.opacity(0.3), lineWidth: 1))

                NavigationLink {
                    KertoStudioView()
                } label: {
                    Label("Otvoriť grafické štúdio a pripraviť kartu", systemImage: "pencil.tip.crop.circle")
                        .font(.headline)
                        .foregroundStyle(gold)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(panel, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
        .background(Color(red: 0.035, green: 0.032, blue: 0.025))
        .navigationTitle("Zebra Print Center")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { probe.disconnect() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("KERTO CARD")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .tracking(2)
                .foregroundStyle(gold)
            Text("ZEBRA PRINT CENTER")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Nastavenie a diagnostika tlačiarne ZC300")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(.vertical, 8)
    }

    private func specification(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(.white.opacity(0.65))
            Spacer(minLength: 12)
            Text(value)
                .foregroundStyle(.white)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}