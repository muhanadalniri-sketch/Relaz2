
import Foundation
import CoreData

final class WOsViewModel: ObservableObject {
    @Published var woNumber: String = ""
    @Published var descText: String = ""
    @Published var date: Date = Date()
    @Published var status: WOStatus = .Open
    @Published var defaultFlow: Bool = true
    
    func load(_ wo: WO) {
        woNumber = wo.woNumber
        descText = wo.descText ?? ""
        date = wo.date
        status = wo.status
    }
    
    func apply(to wo: WO, context: NSManagedObjectContext) throws {
        try ValidationService.validateUniqueWO(number: woNumber, in: context, excluding: wo)
        wo.woNumber = woNumber
        wo.descText = descText.isEmpty ? nil : descText
        wo.date = date
        wo.status = status
    }
    
    func create(in context: NSManagedObjectContext) throws -> WO {
        try ValidationService.validateUniqueWO(number: woNumber, in: context, excluding: nil)
        let o = WO(context: context)
        o.woNumber = woNumber
        o.descText = descText.isEmpty ? nil : descText
        o.date = date
        o.status = status
        return o
    }
}
