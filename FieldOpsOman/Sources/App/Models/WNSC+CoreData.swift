
import Foundation
import CoreData

@objc(WNSC)
public class WNSC: NSManagedObject {}

extension WNSC {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<WNSC> {
        return NSFetchRequest<WNSC>(entityName: "WNSC")
    }
    @NSManaged public var wnscNumber: String
    @NSManaged public var startDate: Date
    @NSManaged public var endDate: Date?
    
    var durationDays: Int? {
        guard let end = endDate else { return nil }
        let days = ceil(end.timeIntervalSince(startDate) / 86400.0)
        return max(Int(days), 0)
    }
    
    var derivedStatus: String {
        if endDate == nil { return NSLocalizedString("status.open", comment: "") }
        return NSLocalizedString("status.completed", comment: "")
    }
}
