import SwiftUI
import UIKit
import VisionKit

struct CaptureImportView: View {
    enum Mode { case camera, scanner }
    let mode: Mode
    let onImport: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var capturedImage: UIImage?
    @State private var scannerError: String?

    var body: some View {
        NavigationStack {
            Group {
                if let capturedImage {
                    VStack(spacing: 18) {
                        Image(uiImage: capturedImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding()
                        Text("Skontroluj sken alebo fotografiu. Po potvrdení sa vloží do aktívneho návrhu karty.")
                            .font(.footnote).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center).padding(.horizontal)
                        Button {
                            onImport(capturedImage)
                            dismiss()
                        } label: {
                            Label("Vložiť do návrhu karty", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.83, green: 0.68, blue: 0.22))
                        .padding(.horizontal)
                        Button("Zopakovať") { self.capturedImage = nil }
                            .buttonStyle(.bordered)
                    }
                } else if mode == .scanner {
                    if VNDocumentCameraViewController.isSupported {
                        DocumentScanner { image in capturedImage = image }
                            .ignoresSafeArea()
                    } else {
                        ContentUnavailableView("Skenovanie nie je dostupné", systemImage: "doc.viewfinder",
                            description: Text("Na tomto zariadení alebo v tomto prostredí nie je dostupný skener dokumentov. Skús fotografovanie alebo import z Fotiek."))
                    }
                } else {
                    CameraCapture { image in capturedImage = image }
                        .ignoresSafeArea()
                }
            }
            .navigationTitle(mode == .scanner ? "Skenovať kartu" : "Odfotiť kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Zavrieť") { dismiss() } }
            }
            .alert("Skenovanie sa nepodarilo", isPresented: Binding(
                get: { scannerError != nil }, set: { if !$0 { scannerError = nil } }
            )) { Button("OK") { scannerError = nil } } message: { Text(scannerError ?? "") }
        }
        .preferredColorScheme(.dark)
    }
}

private struct CameraCapture: UIViewControllerRepresentable {
    let onCapture: (UIImage) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onCapture: onCapture) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        picker.cameraCaptureMode = .photo
        return picker
    }
    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}
    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onCapture: (UIImage) -> Void
        init(onCapture: @escaping (UIImage) -> Void) { self.onCapture = onCapture }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onCapture(image) }
        }
    }
}

private struct DocumentScanner: UIViewControllerRepresentable {
    let onScan: (UIImage) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onScan: onScan) }
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    func updateUIViewController(_ controller: VNDocumentCameraViewController, context: Context) {}
    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onScan: (UIImage) -> Void
        init(onScan: @escaping (UIImage) -> Void) { self.onScan = onScan }
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            guard scan.pageCount > 0 else { return }
            onScan(scan.imageOfPage(at: 0))
        }
    }
}
