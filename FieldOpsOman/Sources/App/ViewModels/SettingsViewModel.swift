
import Foundation
import SwiftUI

final class SettingsViewModel: ObservableObject {
    @AppStorage("languageCode") var languageCode: String = "ar"
    @Published var lockEnabled: Bool = false
}
