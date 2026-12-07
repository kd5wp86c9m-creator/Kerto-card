import SwiftUI
import Network

@MainActor
private final class ZebraConnectionProbe: ObservableObject {
    @Published private(set) var status = "Zatiaľ netestované"
    @Published private(set) var isChecking = false

    private var connection: NWConnection?
    private var activeCheck = UUID()

    func check(address: String) {
        let host = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !host.isEmpty else {
            status = "Zadaj IP adresu tlačiarne."
            return
        }

        connection?.cancel()
        let checkID = UUID()
        activeCheck = checkID
        isChecking = true
        status = "Testujem TCP spojenie na porte 9100…"

        guard let port = NWEndpoint.Port(rawValue: 9100) else {
            status = "Neplatný port."
            isChecking = false
            return
        }

        let candidate = NWConnection(host: NWEndpoint.Host(host), port: port, using: .tcp)
        connection = candidate
        candidate.stateUpdateHandler = { [weak self] state in
            Task { @MainActor [weak self] in
                guard let self, self.activeCheck == checkID else { return }
                switch state {
                case .ready:
                    self.status = "Sieťové spojenie na porte 9100 je dostupné. Model a tlač ešte nie sú potvrdené."
                    self.isChecking = false
                    candidate.cancel()
                case .failed(let error):
                    self.status = "Spojenie sa nepodarilo: \(error.localizedDescription)"
                    self.isChecking = false
                    candidate.cancel()
                case .waiting(let error):
                    self.status = "Čakám na tlačiareň: \(error.localizedDescription)"
                case .cancelled:
                    break
                default:
                    break
                }
            }
        }
        candidate.start(queue: .global(qos: .userInitiated))

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 6_000_000_000)
            guard let self, self.activeCheck == checkID, self.isChecking else { return }
            self.status = "Vypršal čas testu. Skontroluj IP adresu, Wi‑Fi a sieť."
            self.isChecking = false
            candidate.cancel()
        }
    }

    func stop() {
        activeCheck = UUID()
        connection?.cancel()
        connection = nil
        isChecking = false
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

                    TextField("IP adresa ZC300, napr. 192.168.1.50", text: $printerHost)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                        .padding(13)
                        .background(.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 11))
                        .overlay(RoundedRectangle(cornerRadius: 11).stroke(gold.opacity(0.35), lineWidth: 1))

                    Button {
                        probe.check(address: printerHost)
                    } label: {
                        HStack {
                            if probe.isChecking {
                                ProgressView().tint(.black)
                            } else {
                                Image(systemName: "antenna.radiowaves.left.and.right")
                            }
                            Text(probe.isChecking ? "Testujem…" : "Otestovať spojenie")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(gold)
                    .disabled(probe.isChecking)

                    Text(probe.status)
                        .font(.footnote)
                        .foregroundStyle(probe.status.contains("dostupné") ? .green : .white.opacity(0.75))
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
                    Label("ČO JE ZATIAĽ OVERENÉ", systemImage: "info.circle")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(gold)
                    Text("Tento modul testuje dostupnosť TCP portu 9100 v lokálnej sieti. Zatiaľ neposiela tlačové dáta, nenastavuje ribbon ani nekóduje MIFARE. Na tieto funkcie treba použiť kompatibilný ovládač alebo SDK a overiť ich na fyzickej ZC300.")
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
        .onDisappear { probe.stop() }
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
