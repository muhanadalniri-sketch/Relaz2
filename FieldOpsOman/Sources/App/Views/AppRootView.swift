
import SwiftUI

struct AppRootView: View {
    @Environment(\.appTheme) private var theme
    @State private var selectedTab: Int = 0
    @State private var reduceMotion = UIAccessibility.isReduceMotionEnabled
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ThemeSwitchingView(theme: .omanOil) {
                DashboardView()
            }
            .tabItem { Label("nav.dashboard", systemImage: "speedometer") }
            .tag(0)
            
            ThemeSwitchingView(theme: .omanOil) {
                WOListView()
            }
            .tabItem { Label("nav.wo", systemImage: "wrench.and.screwdriver") }
            .tag(1)
            
            ThemeSwitchingView(theme: .nama) {
                WNSCListView()
            }
            .tabItem { Label("nav.wnsc", systemImage: "doc.plaintext") }
            .tag(2)
            
            ThemeSwitchingView(theme: .omanOil) {
                SettingsView()
            }
            .tabItem { Label("nav.settings", systemImage: "gearshape") }
            .tag(3)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.reduceMotionStatusDidChangeNotification)) { _ in
            reduceMotion = UIAccessibility.isReduceMotionEnabled
        }
    }
}
