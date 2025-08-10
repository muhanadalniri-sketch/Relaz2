
import XCTest
@testable import App

final class DurationTests: XCTestCase {
    func testDurationCalculation() throws {
        let w = WNSC(context: DataController(inMemory: true).container.viewContext)
        let cal = Calendar.current
        w.startDate = cal.date(from: DateComponents(year: 2025, month: 1, day: 1))!
        w.endDate = cal.date(from: DateComponents(year: 2025, month: 1, day: 3))!
        XCTAssertEqual(w.durationDays, 2)
    }
}
