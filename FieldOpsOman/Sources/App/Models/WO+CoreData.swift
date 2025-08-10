
import Foundation
import CoreData

@objc(WO)
public class WO: NSManagedObject {}

extension WO {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<WO> {
        return NSFetchRequest<WO>(entityName: "WO")
    }
    @NSManaged public var woNumber: String
    @NSManaged public var descText: String?
    @NSManaged public var date: Date
    @NSManaged public var statusRaw: String
    @NSManaged public var photos: [Data]?
    
    var status: WOStatus {
        get { WOStatus(rawValue: statusRaw) ?? .Open }
        set { statusRaw = newValue.rawValue }
    }
    
    var isTerminal: Bool { status == .Completed }
    
    func advance(defaultFlow: Bool = true) {
        switch status {
        case .Open:
            status = defaultFlow ? .WaitForApproval : .Approved
        case .WaitForApproval:
            status = .Approved
        case .Approved:
            status = .Completed
        case .Completed:
            break
        }
    }
}
