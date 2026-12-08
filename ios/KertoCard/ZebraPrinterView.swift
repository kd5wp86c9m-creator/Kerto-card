import SwiftUI
import Network

struct ZebraPrinterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var address = ""
    @State private var status = "Zadaj IP adresu ZC300 a pripoj sa k rovnakej Wi‑Fi/LAN."
    @State private var isConnecting = false
    @State private var isConnected = false
    @State private var connection: NWConnection?
    @State private var timeoutTask: Task<Void, Never>?
    private let gold = Color(red: 0.83, green: 0.68, blue: 0.22)

    var body: some View {
        NavigationStack {
            Form {
                Section("Zebra ZC300") {
                    HStack(spacing: 10) {
                        Image(systemName: "printer.fill").font(.title2).foregroundStyle(gold)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Zebra ZC300").font(.headline)
                            Text(isConnected ? "Sieťové spojenie aktívne" : "Nepripojená")
                                .font(.caption).foregroundStyle(isConnected ? .green : .secondary)
                        }
                        Spacer()
                        Circle().fill(isConnected ? .green : (isConnecting ? .orange : .gray))
                            .frame(width: 10, height: 10)
                    }
                    TextField("IP adresa, napr. 192.168.1.120", text: $address)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .keyboardType(.numbersAndPunctuation)
                        .disabled(isConnected || isConnecting)
                    Button {
                        if isConnected { disconnect() } else { connect() }
                    } label: {
                        Label(isConnected ? "Odpojiť tlačiareň" : (isConnecting ? "Pripájam…" : "Pripojiť k tlačiarni"),
                              systemImage: isConnected ? "wifi.slash" : "wifi")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(isConnecting)
                    .tint(isConnected ? .red : gold)
                }
                Section("Stav spojenia") {
                    HStack(spacing: 9) {
                        if isConnecting { ProgressView() }
                        Text(status).font(.subheadline)
                    }
                    if isConnected {
                        Text("Spojenie zostáva otvorené, kým nestlačíš Odpojiť alebo neopustíš túto obrazovku.")
                            .font(.footnote).foregroundStyle(.green)
                    }
                }
                Section("Čo toto spojenie znamená") {
                    Text("Aplikácia overí a udržiava TCP spojenie na porte 9100. To potvrdzuje dostupnosť sieťovej služby, nie pripravenosť tlače ani podporu tlačových príkazov ZC300.")
                    Text("Na skutočnú tlač PVC kariet treba kompatibilný Zebra Card Printer SDK alebo podporovaný ovládač/tlačový mostík. Táto obrazovka neposiela neoverené príkazy do tlačiarne.")
                    Text("iPhone a ZC300 musia byť v rovnakej lokálnej sieti. IP adresu nájdeš v menu tlačiarne v časti Network.")
                }.font(.footnote).foregroundStyle(.secondary)
            }
            .navigationTitle("Zebra pripojenie").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Hotovo") { disconnect(); dismiss() }.tint(gold)
                }
            }
            .onDisappear { disconnect() }
        }
        .preferredColorScheme(.dark)
    }

    private func connect() {
        let hostText = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !hostText.isEmpty, let port = NWEndpoint.Port(rawValue: 9100) else {
            status = "Najprv zadaj IP adresu tlačiarne."
            return
        }
        disconnect()
        isConnecting = true
        status = "Vyhľadávam tlačiareň na \(hostText):9100…"
        let candidate = NWConnection(host: NWEndpoint.Host(hostText), port: port, using: .tcp)
        connection = candidate
        candidate.stateUpdateHandler = { state in
            DispatchQueue.main.async {
                guard connection === candidate else { return }
                switch state {
                case .ready:
                    timeoutTask?.cancel()
                    isConnecting = false
                    isConnected = true
                    status = "Pripojené k \(hostText):9100. Spojenie je aktívne."
                case .failed(let error):
                    timeoutTask?.cancel()
                    isConnecting = false
                    isConnected = false
                    status = "Pripojenie zlyhalo: \(error.localizedDescription)"
                    candidate.cancel()
                    connection = nil
                case .cancelled:
                    isConnecting = false
                    isConnected = false
                default: break
                }
            }
        }
        candidate.start(queue: .global(qos: .userInitiated))
        timeoutTask = Task {
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard connection === candidate, isConnecting else { return }
                status = "Časový limit. Skontroluj IP adresu, Wi‑Fi a nastavenie tlačiarne."
                disconnect()
            }
        }
    }

    private func disconnect() {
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
