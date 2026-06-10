//
//  BuyCryptoViewModelExpiryFormattingTests.swift
//  tezco_iosTests
//
//  Pure string-formatting tests for BuyCryptoViewModel.expiryMMYY /
//  expiryDisplayText.
//
//  Both properties are pure string math over the absolute Int inputs
//  expiryMonth / expiryYear:
//      expiryDisplayText = String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
//      expiryMMYY        = String(format: "%02d%02d",  expiryMonth, expiryYear % 100)
//
//  There is NO date dependency in the formatting itself (validation is a
//  separate concern, covered elsewhere). Absolute month/year literals are
//  therefore deterministic here, and these assertions stay green regardless of
//  when they run.
//
//  NOTE: this file lives next to BuyCryptoViewModelTests.swift (which exercises
//  parsing / validation). It uses a distinct test-case class name to avoid a
//  duplicate-symbol collision while remaining a standalone new file.
//

import XCTest
@testable import tezco_ios

@MainActor
final class BuyCryptoViewModelExpiryFormattingTests: XCTestCase {

    // MARK: - Helpers

    private func makeVM() -> BuyCryptoViewModel {
        BuyCryptoViewModel()
    }

    /// Sets absolute expiry inputs on a fresh VM and returns it.
    private func makeVM(month: Int, year: Int) -> BuyCryptoViewModel {
        let vm = makeVM()
        vm.expiryMonth = month
        vm.expiryYear = year
        return vm
    }

    // MARK: - Acceptance: month 6 / year 2026

    func test_expiry_june2026_formatsBothProperties() {
        let vm = makeVM(month: 6, year: 2026)
        XCTAssertEqual(vm.expiryMMYY, "0626")
        XCTAssertEqual(vm.expiryDisplayText, "06/26")
        // Width invariants.
        XCTAssertEqual(vm.expiryMMYY.count, 4)
        XCTAssertEqual(vm.expiryDisplayText.count, 5)
    }

    // MARK: - Zero-padding: single-digit month → leading "01"

    func test_expiry_january2030_zeroPadsSingleDigitMonth() {
        let vm = makeVM(month: 1, year: 2030)
        XCTAssertEqual(vm.expiryMMYY, "0130")
        XCTAssertEqual(vm.expiryDisplayText, "01/30")
        XCTAssertEqual(vm.expiryMMYY.count, 4)
        XCTAssertEqual(vm.expiryDisplayText.count, 5)
    }

    // MARK: - Two-digit month, high year: no padding needed

    func test_expiry_december2099_twoDigitMonthAndYear() {
        let vm = makeVM(month: 12, year: 2099)
        XCTAssertEqual(vm.expiryMMYY, "1299")
        XCTAssertEqual(vm.expiryDisplayText, "12/99")
        XCTAssertEqual(vm.expiryMMYY.count, 4)
        XCTAssertEqual(vm.expiryDisplayText.count, 5)
    }

    // MARK: - Modulo: year ≥ 2100 proves `% 100` (wrap, not truncation)

    func test_expiry_november2105_yearModuloWrapsToLowYY() {
        // 2105 % 100 == 5 → "05". A truncation bug would have produced "21".
        let vm = makeVM(month: 11, year: 2105)
        XCTAssertEqual(vm.expiryMMYY, "1105")
        XCTAssertEqual(vm.expiryDisplayText, "11/05")
        XCTAssertEqual(vm.expiryMMYY.count, 4)
        XCTAssertEqual(vm.expiryDisplayText.count, 5)
    }

    // MARK: - Modulo edge: year % 100 == 0 must still pad to "00"

    func test_expiry_september2100_yearModuloZeroPadsToDoubleZero() {
        // 2100 % 100 == 0 → "00".
        let vm = makeVM(month: 9, year: 2100)
        XCTAssertEqual(vm.expiryMMYY, "0900")
        XCTAssertEqual(vm.expiryDisplayText, "09/00")
        XCTAssertEqual(vm.expiryMMYY.count, 4)
        XCTAssertEqual(vm.expiryDisplayText.count, 5)
    }

    // MARK: - Invariant: MMYY == displayText with the slash removed

    func test_expiry_mmyyEqualsDisplayTextWithoutSlash() {
        let vm = makeVM(month: 6, year: 2026)
        XCTAssertEqual(
            vm.expiryMMYY,
            vm.expiryDisplayText.replacingOccurrences(of: "/", with: "")
        )
    }
}
