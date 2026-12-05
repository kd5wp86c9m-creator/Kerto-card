import CoreNFC
import Foundation
import Combine

final class NFCReaderManager: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    @Published private(set) var records: [String] = []
    @Published private(set) var status = "Pripravené na skenovanie"
    @Published private(set) var isScanning = false

    private var session: NFCNDEFReaderSession?

    func beginScanning() {
        guard NFCNDEFReaderSession.readingAvailable else {
            status = "Toto zariadenie nepodporuje NFC čítanie."
            return
        }

        records = []
        status = "Prilož NFC štítok alebo kartu k hornej časti iPhonu."
        isScanning = true

        let newSession = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: true)
        newSession.alertMessage = "Prilož NFC štítok alebo kartu k iPhonu."
        session = newSession
        newSession.begin()
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        let parsed = messages.flatMap { message in
            message.records.map { record -> String in
                let type = String(data: record.type, encoding: .utf8) ?? record.type.map { String(format: "%02X", $0) }.joined()
                let payload = String(data: record.payload, encoding: .utf8)
                let payloadDescription = payload?.isEmpty == false ? payload! : record.payload.map { String(format: "%02X", $0) }.joined(separator: " ")
                return "Typ: \(type)\nTNF: \(record.typeNameFormat.rawValue)\nDáta: \(payloadDescription)"
            }
        }

        DispatchQueue.main.async {
            self.records = parsed
            self.status = parsed.isEmpty ? "Na značke sa nenašli čitateľné NDEF záznamy." : "NFC značka bola prečítaná."
            self.isScanning = false
        }
        session.alertMessage = "Čítanie dokončené."
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            self.isScanning = false
            self.session = nil
            if let nfcError = error as? NFCReaderError,
               nfcError.code == .readerSessionInvalidationErrorUserCanceled {
                self.status = "Skenovanie bolo zrušené."
            } else if self.records.isEmpty {
                self.status = error.localizedDescription
            }
        }
    }
}
