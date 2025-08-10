
import XCTest
@testable import App

final class ColorMappingTests: XCTestCase {
    func testSemanticColorsToggle() {
        DesignTokens.useSemanticStatusColors = true
        XCTAssertNotEqual(WOStatus.Open.color, .gray)
        DesignTokens.useSemanticStatusColors = false
        XCTAssertEqual(WOStatus.Open.color, .gray)
        DesignTokens.useSemanticStatusColors = true
    }
}
