
import Foundation
import PDFKit
import SwiftUI
import CoreData

enum ExportService {
    static func exportCSV(month: Int, year: Int, context: NSManagedObjectContext) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FieldOps-\(year)-\(month).csv")
        var rows: [String] = []
        rows.append("Type,Number,Date,Status,Description,DurationDays")
        
        // WOs
        let wreq: NSFetchRequest<WO> = WO.fetchRequest()
        let cal = Calendar.current
        wreq.predicate = NSPredicate(format: "date >= %@ AND date < %@",
                                     cal.date(from: DateComponents(year: year, month: month, day: 1))! as NSDate,
                                     cal.date(byAdding: .month, value: 1, to: cal.date(from: DateComponents(year: year, month: month, day: 1))!)! as NSDate)
        let wos = (try? context.fetch(wreq)) ?? []
        for w in wos {
            let d = ISO8601DateFormatter().string(from: w.date)
            rows.append("WO,\(w.woNumber),\(d),\(w.statusRaw),\"\(w.descText ?? "")\",")
        }
        
        // WNSC (use start date month)
        let nreq: NSFetchRequest<WNSC> = WNSC.fetchRequest()
        nreq.predicate = NSPredicate(format: "startDate >= %@ AND startDate < %@",
                                     cal.date(from: DateComponents(year: year, month: month, day: 1))! as NSDate,
                                     cal.date(byAdding: .month, value: 1, to: cal.date(from: DateComponents(year: year, month: month, day: 1))!)! as NSDate)
        let ns = (try? context.fetch(nreq)) ?? []
        for n in ns {
            let d = ISO8601DateFormatter().string(from: n.startDate)
            rows.append("WNSC,\(n.wnscNumber),\(d),\(n.derivedStatus),,\(n.durationDays ?? 0)")
        }
        try rows.joined(separator: "\n").data(using: .utf8)?.write(to: url)
        return url
    }
    
    static func exportMonthlyPDF(month: Int, year: Int, context: NSManagedObjectContext) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FieldOps-\(year)-\(month).pdf")
        let pdf = PDFDocument()
        let page = PDFPage(image: renderSummaryImage(month: month, year: year, context: context))!
        pdf.insert(page, at: 0)
        pdf.write(to: url)
        return url
    }
    
    private static func renderSummaryImage(month: Int, year: Int, context: NSManagedObjectContext) -> UIImage {
        let size = CGSize(width: 1240, height: 1754) // A4 @ ~150dpi
        UIGraphicsBeginImageContextWithOptions(size, true, 2)
        let ctx = UIGraphicsGetCurrentContext()!
        UIColor.white.setFill()
        ctx.fill(CGRect(origin: .zero, size: size))
        
        // Title
        let title = "FieldOps Oman — \(year)/\(month)"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 34),
            .foregroundColor: UIColor.black
        ]
        title.draw(at: CGPoint(x: 80, y: 80), withAttributes: attrs)
        
        // Simple stats
        let wreq: NSFetchRequest<WO> = WO.fetchRequest()
        let nreq: NSFetchRequest<WNSC> = WNSC.fetchRequest()
        let cal = Calendar.current
        wreq.predicate = NSPredicate(format: "date >= %@ AND date < %@",
                                     cal.date(from: DateComponents(year: year, month: month, day: 1))! as NSDate,
                                     cal.date(byAdding: .month, value: 1, to: cal.date(from: DateComponents(year: year, month: month, day: 1))!)! as NSDate)
        nreq.predicate = NSPredicate(format: "startDate >= %@ AND startDate < %@",
                                     cal.date(from: DateComponents(year: year, month: month, day: 1))! as NSDate,
                                     cal.date(byAdding: .month, value: 1, to: cal.date(from: DateComponents(year: year, month: month, day: 1))!)! as NSDate)
        let wCount = (try? context.count(for: wreq)) ?? 0
        let nCount = (try? context.count(for: nreq)) ?? 0
        
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20),
            .foregroundColor: UIColor.darkGray
        ]
        ("WO this month: \(wCount)").draw(at: CGPoint(x: 80, y: 160), withAttributes: bodyAttrs)
        ("WNSC this month: \(nCount)").draw(at: CGPoint(x: 80, y: 190), withAttributes: bodyAttrs)
        
        let img = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return img
    }
}
