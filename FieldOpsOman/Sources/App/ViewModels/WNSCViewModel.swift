
import Foundation
import CoreData

final class WNSCViewModel: ObservableObject {
    @Published var wnscNumber: String = ""
    @Published var startDate: Date = Date()
    @Published var endDate: Date? = nil
    
    func load(_ e: WNSC) {
        wnscNumber = e.wnscNumber
        startDate = e.startDate
        endDate = e.endDate
    }
    func apply(to e: WNSC, context: NSManagedObjectContext) throws {
        try ValidationService.validateUniqueWNSC(number: wnscNumber, in: context, excluding: e)
        try ValidationService.validateDates(start: startDate, end: endDate)
        e.wnscNumber = wnscNumber
        e.startDate = startDate
        e.endDate = endDate
    }
    func create(in context: NSManagedObjectContext) throws -> WNSC {
        try ValidationService.validateUniqueWNSC(number: wnscNumber, in: context, excluding: nil)
        try ValidationService.validateDates(start: startDate, end: endDate)
        let e = WNSC(context: context)
        e.wnscNumber = wnscNumber
        e.startDate = startDate
        e.endDate = endDate
        return e
    }
}
