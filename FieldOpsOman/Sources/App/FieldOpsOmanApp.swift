
import SwiftUI

@main
struct FieldOpsOmanApp: App {
    @StateObject private var dataController = DataController()
    @AppStorage("languageCode") private var languageCode: String = "ar"
    @Environment(\.layoutDirection) var layoutDirection
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(dataController)
                .environment(\.managedObjectContext, dataController.container.viewContext)
                .environment(\.locale, .init(identifier: languageCode))
                .environment(\.layoutDirection, languageCode == "ar" ? .rightToLeft : .leftToRight)
                .environment(\.appTheme, .omanOil) // default
                .onAppear { dataController.seedIfNeeded() }
        }
    }
}
