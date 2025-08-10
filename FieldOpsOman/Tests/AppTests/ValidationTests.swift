
import XCTest
import CoreData
@testable import App

final class ValidationTests: XCTestCase {
    func testUniqueWOValidation() throws {
        let dc = DataController(inMemory: true)
        let ctx = dc.container.viewContext
        let a = WO(context: ctx); a.woNumber = "X-1"; a.date = Date(); a.status = .Open
        try ctx.save()
        XCTAssertThrowsError(try ValidationService.validateUniqueWO(number: "X-1", in: ctx))
        XCTAssertNoThrow(try ValidationService.validateUniqueWO(number: "X-2", in: ctx))
    }
    
    func testDateValidation() {
        XCTAssertThrowsError(try ValidationService.validateDates(start: Date(), end: Date(timeIntervalSinceNow: -1)))
        XCTAssertNoThrow(try ValidationService.validateDates(start: Date(), end: nil))
    }
}
