
import SwiftUI

enum AppThemeKind {
    case omanOil, nama
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue: AppThemeKind = .omanOil
}

extension EnvironmentValues {
    var appTheme: AppThemeKind {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

struct ThemeSwitchingView<Content: View>: View {
    let theme: AppThemeKind
    let content: () -> Content
    var body: some View {
        content()
            .environment(\.appTheme, theme)
    }
}
