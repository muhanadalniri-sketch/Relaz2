
import Foundation
import CoreData

enum ValidationError: LocalizedError {
    case requiredRef
    case uniqueRef
    case invalidDates
    
    var errorDescription: String? {
        switch self {
        case .requiredRef: return NSLocalizedString("error.required.ref", comment: "")
        case .uniqueRef: return NSLocalizedString("error.unique.ref", comment: "")
        case .invalidDates: return NSLocalizedString("error.date.invalid", comment: "")
        }
    }
}

enum ValidationService {
    static func validateUniqueWO(number: String, in context: NSManagedObjectContext, excluding object: WO? = nil) throws {
        if number.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw ValidationError.requiredRef
        }
        let req: NSFetchRequest<WO> = WO.fetchRequest()
        req.predicate = NSPredicate(format: "woNumber == %@", number)
        let list = try context.fetch(req)
        let conflict = list.first { $0.objectID != object?.objectID }
        if conflict != nil { throw ValidationError.uniqueRef }
    }
    
    static func validateUniqueWNSC(number: String, in context: NSManagedObjectContext, excluding object: WNSC? = nil) throws {
        if number.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw ValidationError.requiredRef
        }
        let req: NSFetchRequest<WNSC> = WNSC.fetchRequest()
        req.predicate = NSPredicate(format: "wnscNumber == %@", number)
        let list = try context.fetch(req)
        let conflict = list.first { $0.objectID != object?.objectID }
        if conflict != nil { throw ValidationError.uniqueRef }
    }
    
    static func validateDates(start: Date, end: Date?) throws {
        if let end = end, end < start { throw ValidationError.invalidDates }
    }
}
