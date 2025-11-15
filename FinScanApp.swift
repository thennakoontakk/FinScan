import SwiftUI

@main
struct FinScanApp: App {
    let persistenceController = CoreDataManager.shared

    var body: some Scene {
        WindowGroup {
            #if os(iOS)
            ContentView_iOS()
                .environment(\.managedObjectContext, persistenceController.context)
            #elseif os(tvOS)
            ContentView_tvOS()
                .environment(\.managedObjectContext, persistenceController.context)
            #endif
        }
    }
}