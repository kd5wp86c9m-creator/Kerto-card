import SwiftUI
import Network

struct ZebraPrinterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var address = ""
    @State private var status = "Zadaj IP adresu tlačiarne z jej sieťových informácií."
    @State private var isTesting = false
    @State private var connection: NWConnection?
    private let gold = Color(red: 0.83, green: 0.68, blue: 0.22)

    var body: some View {
        NavigationStack {
            Form {
                Section("Tlačiareň") {
                    Label("Zebra ZC300", systemImage: "printer.fill").font(.headline)
                    TextField("IP adresa, napr. 192.168.1.120", text: $address)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                }
                Section("Diagnostika") {
                    HStack { if isTesting { ProgressView() }; Text(status).font(.subheadline) }
                    Button { testConnection() } label: {
                        Label(isTesting ? "Testujem…" : "Otestovať sieťové spojenie", systemImage: "network")
                            .frame(maxWidth: .infinity)
                    }.disabled(isTesting || address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty).tint(gold)
                }
                Section("Dôležité") {
                    Text("Tento krok overuje iba dostupnosť sieťového portu 9100. Neposiela tlačové dáta a nepotvrdzuje pripravenosť tlače. Finálne odosielanie úloh musí používať podporovaný ovládač alebo Zebra Card Printer SDK.")
                    Text("iPhone a tlačiareň musia byť v rovnakej Wi‑Fi/LAN sieti. IP adresu nájdeš v menu tlačiarne: Info → Wired Network alebo Wireless Network.")
                }.font(.footnote).foregroundStyle(.secondary)
            }
            .navigationTitle("Zebra pripojenie").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Hotovo") { connection?.cancel(); dismiss() }.tint(gold) } }
            .onDisappear { connection?.cancel() }
        }.preferredColorScheme(.dark)
    }

    private func testConnection() {
        let hostText = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !hostText.isEmpty, let port = NWEndpoint.Port(rawValue: 9100) else {
            status = "Zadaj platnú IP adresu tlačiarne."; return
        }
        connection?.cancel(); isTesting = true
        status = "Testujem dostupnosť portu 9100…"
        let candidate = NWConnection(host: NWEndpoint.Host(hostText), port: port, using: .tcp)
        connection = candidate
        candidate.stateUpdateHandler = { state in
            DispatchQueue.main.async {
                guard connection === candidate else { return }
                switch state {
                case .ready:
                    status = "Port 9100 je dostupný. Toto ešte nepotvrdzuje pripravenosť tlače."
                    isTesting = false; candidate.cancel()
                case .failed:
                    status = "Port 9100 nie je dostupný. Skontroluj IP adresu a sieť."
                    isTesting = false; candidate.cancel()
                case .cancelled: isTesting = false
                default: break
                }
            }
        }
        candidate.start(queue: .global(qos: .userInitiated))
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            guard connection === candidate, isTesting else { return }
            status = "Časový limit. Tlačiareň neodpovedala."
            isTesting = false; candidate.cancel()
        }
    }
}
