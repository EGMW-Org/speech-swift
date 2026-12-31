import XCTest
@testable import ParakeetASR

final class TDTFrameCursorTests: XCTestCase {
    func testTokenWithDurationZeroStaysOnItsFrame() {
        // Regression: "10,000" lost a zero, because the next digit sat on the same frame.
        var cursor = TDTFrameCursor()
        cursor.advanceAfterToken(duration: 2)
        cursor.advanceAfterToken(duration: 0)
        XCTAssertEqual(cursor.frame, 2)
        cursor.advanceAfterToken(duration: 1)
        XCTAssertEqual(cursor.frame, 3)
    }

    func testBlankAdvancesByItsDurationAndAtLeastOneFrame() {
        var cursor = TDTFrameCursor()
        cursor.advanceAfterBlank(duration: 0)
        XCTAssertEqual(cursor.frame, 1)
        cursor.advanceAfterBlank(duration: 4)
        XCTAssertEqual(cursor.frame, 5)
    }

    func testFrameLimitForcesProgress() {
        var cursor = TDTFrameCursor(maxSymbolsPerFrame: 3)
        for _ in 0..<2 { cursor.advanceAfterToken(duration: 0) }
        XCTAssertEqual(cursor.frame, 0)
        cursor.advanceAfterToken(duration: 0)
        XCTAssertEqual(cursor.frame, 1)
    }

    func testFrameLimitCountsEachFrameSeparately() {
        var cursor = TDTFrameCursor(maxSymbolsPerFrame: 2)
        cursor.advanceAfterToken(duration: 0)
        cursor.advanceAfterToken(duration: 1)
        cursor.advanceAfterToken(duration: 0)
        XCTAssertEqual(cursor.frame, 1)
    }
}
