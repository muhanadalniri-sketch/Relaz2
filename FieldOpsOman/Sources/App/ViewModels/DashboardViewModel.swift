
import Foundation
import CoreData
import Combine

final class DashboardViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedStatus: WOStatus? = nil
    
    func filterPredicate(month: Int? = nil, year: Int? = nil) -> NSPredicate? {
        var subs: [NSPredicate] = []
        if !searchText.isEmpty {
            subs.append(NSPredicate(format: "woNumber CONTAINS[cd] %@ OR descText CONTAINS[cd] %@", searchText, searchText))
        }
        if let s = selectedStatus {
            subs.append(NSPredicate(format: "statusRaw == %@", s.rawValue))
        }
        if let month = month, let year = year {
            let cal = Calendar.current
            let start = cal.date(from: DateComponents(year: year, month: month, day: 1))!
            let end = cal.date(byAdding: .month, value: 1, to: start)!
            subs.append(NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate))
        }
        if subs.isEmpty { return nil }
        return NSCompoundPredicate(andPredicateWithSubpredicates: subs)
    }
}
