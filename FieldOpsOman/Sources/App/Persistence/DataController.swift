
import Foundation
import CoreData
import SwiftUI

final class DataController: ObservableObject {
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Model")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Unresolved error \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            try? context.save()
        }
    }
    
    func seedIfNeeded() {
        let context = container.viewContext
        let req: NSFetchRequest<WO> = WO.fetchRequest()
        req.fetchLimit = 1
        let count = (try? context.count(for: req)) ?? 0
        guard count == 0 else { return }
        
        // Seed WO
        for i in 1...6 {
            let wo = WO(context: context)
            wo.woNumber = "WO-\(1000 + i)"
            wo.date = Date().addingTimeInterval(Double(-i) * 86400)
            wo.status = [WOStatus.Open, .WaitForApproval, .Approved, .Completed].randomElement()!
            wo.descText = "Sample WO \(i)"
        }
        // Seed WNSC
        for i in 1...6 {
            let w = WNSC(context: context)
            w.wnscNumber = "WNSC-\(2000 + i)"
            w.startDate = Date().addingTimeInterval(Double(-i*3) * 86400)
            if Bool.random() { w.endDate = Date().addingTimeInterval(Double(-i) * 86400) }
        }
        try? context.save()
    }
}
