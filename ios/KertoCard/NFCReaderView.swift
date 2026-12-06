import SwiftUI

struct NFCReaderView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var reader = NFCReaderManager()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.032, blue: 0.025).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.on.rectangle.angled")
                                .font(.system(size: 18, weight: .semibold))
                            Text("KERTO CARD")
                                .font(.caption.weight(.black))
                                .tracking(2)
                        }
                        .foregroundStyle(Color(red: 0.88, green: 0.72, blue: 0.31))
                        .padding(.top, 24)
                        Image(systemName: "wave.3.right")
                            .font(.system(size: 48, weight: .medium))
                            .foregroundStyle(Color(red: 0.88, green: 0.72, blue: 0.31))
                        Text("KERTO NFC").font(.title.bold()).foregroundStyle(.white)
                        Text("Čítačka NFC štítkov a kariet")
                            .foregroundStyle(.white.opacity(0.7))
                        Text(reader.status)
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal)
                        Button {
                            reader.beginScanning()
                        } label: {
                            Label(reader.isScanning ? "Skenovanie…" : "Spustiť NFC skenovanie",
                                  systemImage: "wave.3.right")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.83, green: 0.68, blue: 0.22))
                        .disabled(reader.isScanning)
                        .padding(.horizontal)

                        if !reader.records.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("NAČÍTANÉ ZÁZNAMY")
                                    .font(.caption.bold())
                                    .tracking(1.5)
                                    .foregroundStyle(Color(red: 0.83, green: 0.68, blue: 0.22))
                                ForEach(Array(reader.records.enumerated()), id: \.offset) { _, record in
                                    Text(record)
                                        .font(.system(.footnote, design: .monospaced))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(12)
                                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                                }
                            }
                            .padding(.horizontal)
                        }
                        Text("Táto verzia číta NDEF záznamy. Ďalšie protokoly a typy čipov, napríklad ISO 7816 a MIFARE, budú doplnené samostatnými modulmi podľa možností iOS a oprávnení Apple.")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 22)
                            .padding(.bottom, 24)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Hotovo") { dismiss() }
                        .foregroundStyle(Color(red: 0.83, green: 0.68, blue: 0.22))
                }
            }
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
    }
}
