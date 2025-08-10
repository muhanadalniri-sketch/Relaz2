
import SwiftUI

struct SettingsView: View {
    @StateObject private var vm = SettingsViewModel()
    @StateObject private var lock = FaceIDLockService()
    
    var body: some View {
        Form {
            Section(header: Text("settings.language")) {
                Picker("", selection: $vm.languageCode) {
                    Text("settings.lang.ar").tag("ar")
                    Text("settings.lang.en").tag("en")
                }.pickerStyle(.segmented)
            }
            Section(header: Text("settings.faceid")) {
                Toggle("Enabled", isOn: $vm.lockEnabled)
                    .onChange(of: vm.lockEnabled) { enabled in
                        if enabled { lock.lock() } else { lock.isLocked = false }
                    }
                if lock.isLocked {
                    ConcaveBevelButton {
                        Task { _ = await lock.unlockIfPossible() }
                    } content: { Text("Unlock") }
                }
            }
            Section(header: Text("Export")) {
                Text("Exports are available from WO detail.")
            }
            Section(header: Text("Semantic Colors")) {
                Toggle("Use semantic status colors", isOn: Binding(
                    get: { DesignTokens.useSemanticStatusColors },
                    set: { DesignTokens.useSemanticStatusColors = $0 }
                ))
            }
        }
        .navigationTitle(Text("nav.settings"))
    }
}
