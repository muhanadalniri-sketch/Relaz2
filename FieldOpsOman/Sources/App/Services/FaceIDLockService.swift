
import LocalAuthentication
import Foundation

final class FaceIDLockService: ObservableObject {
    @Published var isLocked: Bool = false
    
    func lock() { isLocked = true }
    
    func unlockIfPossible() async -> Bool {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "افتح التطبيق باستخدام البصمة/Face ID"
            do {
                let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
                await MainActor.run { self.isLocked = !success }
                return success
            } catch { }
        }
        return false
    }
}
