import Foundation
import LocalAuthentication

@MainActor
final class AppSecurity: ObservableObject {
    @Published private(set) var isLocked = false
    @Published private(set) var biometricAvailable = false
    @Published var message: String?

    private var backgroundedAt: Date?
    private let lockAfter: TimeInterval = 5 * 60

    init() {
        var error: NSError?
        biometricAvailable = LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    func didBecomeInactive() {
        backgroundedAt = Date()
    }

    func didBecomeActive() {
        guard let backgroundedAt,
              Date().timeIntervalSince(backgroundedAt) >= lockAfter else { return }
        isLocked = true
        Task { await authenticate() }
    }

    func authenticate() async {
        let context = LAContext()
        context.localizedCancelTitle = "Zostať zamknuté"
        do {
            try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Odomkni svoje KERTO CARD štúdio."
            )
            isLocked = false
            message = nil
            backgroundedAt = nil
        } catch {
            isLocked = true
            message = "Overenie sa nepodarilo. Skús to znova."
        }
    }
}
