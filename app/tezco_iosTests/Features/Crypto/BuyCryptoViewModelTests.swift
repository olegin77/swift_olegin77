//
//  BuyCryptoViewModelTests.swift
//  tezco_iosTests
//
//  Unit tests for BuyCryptoViewModel.parsedAmount.
//

import XCTest
@testable import tezco_ios

@MainActor
final class BuyCryptoViewModelTests: XCTestCase {

    // MARK: - Helpers

    private func makeVM() -> BuyCryptoViewModel {
        BuyCryptoViewModel()
    }

    // MARK: - parsedAmount

    func test_parsedAmount_emptyString_isNil() {
        let vm = makeVM()
        vm.amount = ""
        XCTAssertNil(vm.parsedAmount)
    }

    func test_parsedAmount_nonNumericString_isNil() {
        let vm = makeVM()
        vm.amount = "abc"
        XCTAssertNil(vm.parsedAmount)
    }

    func test_parsedAmount_decimalString_parses() {
        let vm = makeVM()
        vm.amount = "2.5"
        XCTAssertEqual(vm.parsedAmount, 2.5)
    }

    func test_parsedAmount_commaIsNormalizedToDot() {
        let vm = makeVM()
        vm.amount = "1,5"
        XCTAssertEqual(vm.parsedAmount, 1.5)
    }

    func test_parsedAmount_largeIntegerString_parses() {
        let vm = makeVM()
        vm.amount = "10000"
        XCTAssertEqual(vm.parsedAmount, 10000.0)
    }

    func test_parsedAmount_integerString_parses() {
        let vm = makeVM()
        vm.amount = "7"
        XCTAssertEqual(vm.parsedAmount, 7.0)
    }

    // MARK: - isAmountFilled boundary tests (inclusive 0.005...10000)

    func test_isAmountFilled_emptyString_isFalse() {
        let vm = makeVM()
        vm.amount = ""
        XCTAssertFalse(vm.isAmountFilled)
    }

    func test_isAmountFilled_nonNumericString_isFalse() {
        let vm = makeVM()
        vm.amount = "abc"
        XCTAssertFalse(vm.isAmountFilled)
    }

    func test_isAmountFilled_lowerBound_isTrue() {
        let vm = makeVM()
        vm.amount = "0.005"
        XCTAssertTrue(vm.isAmountFilled)
    }

    func test_isAmountFilled_belowMin_isFalse() {
        let vm = makeVM()
        vm.amount = "0.004"
        XCTAssertFalse(vm.isAmountFilled)
    }

    func test_isAmountFilled_upperBound_isTrue() {
        let vm = makeVM()
        vm.amount = "10000"
        XCTAssertTrue(vm.isAmountFilled)
    }

    func test_isAmountFilled_aboveMax_isFalse() {
        let vm = makeVM()
        vm.amount = "10000.01"
        XCTAssertFalse(vm.isAmountFilled)
    }

    func test_isAmountFilled_aboveMaxInteger_isFalse() {
        let vm = makeVM()
        vm.amount = "10001"
        XCTAssertFalse(vm.isAmountFilled)
    }

    func test_isAmountFilled_midRange_isTrue() {
        let vm = makeVM()
        vm.amount = "1"
        XCTAssertTrue(vm.isAmountFilled)
    }

    func test_isAmountFilled_commaLowerBound_isTrue() {
        let vm = makeVM()
        vm.amount = "0,005"
        XCTAssertTrue(vm.isAmountFilled)
    }

    // MARK: - cleanedCard (strips ONLY spaces)

    func test_cleanedCard_spacedInput_stripsSpaces() {
        let vm = makeVM()
        vm.cardNumber = "8600 1234 5678 9012"
        XCTAssertEqual(vm.cleanedCard, "8600123456789012")
    }

    func test_cleanedCard_noSpaceInput_passesThroughUnchanged() {
        let vm = makeVM()
        vm.cardNumber = "8600123456789012"
        XCTAssertEqual(vm.cleanedCard, "8600123456789012")
    }

    func test_cleanedCard_emptyString_isEmpty() {
        let vm = makeVM()
        vm.cardNumber = ""
        XCTAssertEqual(vm.cleanedCard, "")
    }

    func test_cleanedCard_doesNotStripNonSpaceCharacters_keepsDash() {
        // Documents that cleanedCard removes ONLY spaces, not other separators.
        let vm = makeVM()
        vm.cardNumber = "8600-1234"
        XCTAssertEqual(vm.cleanedCard, "8600-1234")
    }

    // MARK: - isCardValidLength (strictly cleanedCard.count == 16)

    func test_isCardValidLength_sixteenDigits_isTrue() {
        let vm = makeVM()
        vm.cardNumber = "8600123456789012"
        XCTAssertTrue(vm.isCardValidLength)
    }

    func test_isCardValidLength_spacedSixteenDigits_isTrue() {
        // 19-char spaced form collapses to 16 digits after stripping spaces.
        let vm = makeVM()
        vm.cardNumber = "8600 1234 5678 9012"
        XCTAssertTrue(vm.isCardValidLength)
    }

    func test_isCardValidLength_fifteenDigits_isFalse() {
        let vm = makeVM()
        vm.cardNumber = "860012345678901"
        XCTAssertFalse(vm.isCardValidLength)
    }

    func test_isCardValidLength_seventeenDigits_isFalse() {
        let vm = makeVM()
        vm.cardNumber = "86001234567890123"
        XCTAssertFalse(vm.isCardValidLength)
    }

    func test_isCardValidLength_emptyString_isFalse() {
        let vm = makeVM()
        vm.cardNumber = ""
        XCTAssertFalse(vm.isCardValidLength)
    }

    // MARK: - isCardFilled (covers PRIVATE validateCardNumber via public surface)
    //
    // `validateCardNumber` is private and delegates to
    // CardValidationHelper.validateCardNumber(required: true, checkLength: true).
    // It is exercised only through the public computed property:
    //   isCardFilled = isCardValidLength && validateCardNumber(cardNumber).isEmpty
    // We never call vm.validateCardNumber directly (it is not public API), and we
    // assert only Bool surfaces — never localized error text.

    // VALID — accepted Uzbek vendor prefixes, 16 digits.

    func test_isCardFilled_uzcardPrefix8600_isTrue() {
        let vm = makeVM()
        vm.cardNumber = "8600123456789012"
        XCTAssertTrue(vm.isCardFilled)
    }

    func test_isCardFilled_uzcardAltPrefix5614_isTrue() {
        let vm = makeVM()
        vm.cardNumber = "5614123456789012"
        XCTAssertTrue(vm.isCardFilled)
    }

    func test_isCardFilled_humoPrefix9860_isTrue() {
        let vm = makeVM()
        vm.cardNumber = "9860123456789012"
        XCTAssertTrue(vm.isCardFilled)
    }

    func test_isCardFilled_spacedValidCard_isTrue() {
        // Spaces are stripped before length and vendor checks.
        let vm = makeVM()
        vm.cardNumber = "8600 1234 5678 9012"
        XCTAssertTrue(vm.isCardFilled)
    }

    // INVALID — each fails for a distinct reason.

    func test_isCardFilled_emptyString_isFalse() {
        // Required + length 0 → false.
        let vm = makeVM()
        vm.cardNumber = ""
        XCTAssertFalse(vm.isCardFilled)
    }

    func test_isCardFilled_nonUzbekVendorSixteenDigits_isFalse() {
        // 16 digits, valid length, but Visa prefix (4111) is rejected:
        // only 8600 / 5614 / 9860 vendors are allowed.
        let vm = makeVM()
        vm.cardNumber = "4111111111111111"
        XCTAssertFalse(vm.isCardFilled)
    }

    func test_isCardFilled_nonDigitCharacters_isFalse() {
        // Cleaned length is 16 (count passes) but contains letters → rejected.
        let vm = makeVM()
        vm.cardNumber = "8600abcd56789012"
        XCTAssertFalse(vm.isCardFilled)
    }

    func test_isCardFilled_twelveDigits_isFalse() {
        // 12 digits fails the strict == 16 length gate.
        let vm = makeVM()
        vm.cardNumber = "860012345678"
        XCTAssertFalse(vm.isCardFilled)
    }

    func test_isCardFilled_seventeenDigits_isFalse() {
        // 17 digits fails the strict == 16 length gate.
        let vm = makeVM()
        vm.cardNumber = "86001234567890123"
        XCTAssertFalse(vm.isCardFilled)
    }

    // MARK: - isExpiryValid + validateExpiry() (covers PRIVATE validateExpiryDate)
    //
    // `validateExpiryDate(expiryMonth:year:)` is private. It builds an "MM/YY" string
    // (`String(format: "%02d/%02d", month, year % 100)`) and delegates to
    // CardValidationHelper.validateExpiryDate(_:required:). We exercise it only through:
    //   - the public computed property `isExpiryValid` (error.isEmpty), and
    //   - the public action `validateExpiry()` (writes `errors.expiryDate`).
    //
    // DATE-RELATIVE BY CONSTRUCTION: all inputs are derived from Calendar.current
    // relative to Date(). No year/month literal is ever used as expiry input, so the
    // suite stays green as the calendar advances. We assert only Bool / isEmpty surfaces
    // on errors — localized error strings are environment-dependent and never compared.
    //
    // Note the helper compares two-digit years (`year % 100`), so a future Int year and
    // a previous Int year correctly round-trip through the "%02d/%02d" formatting.

    private var calNow: (cal: Calendar, now: Date, curM: Int, curY: Int) {
        let cal = Calendar.current
        let now = Date()
        let curM = cal.component(.month, from: now)
        let curY = cal.component(.year, from: now)
        return (cal, now, curM, curY)
    }

    // (a) current month + year → valid (equal year && equal month is NOT expired).
    func test_isExpiryValid_currentMonthAndYear_isTrue() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = ctx.curM
        vm.expiryYear = ctx.curY
        XCTAssertTrue(vm.isExpiryValid)
    }

    // (b) next year, January → valid (future year).
    func test_isExpiryValid_nextYearJanuary_isTrue() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = 1
        vm.expiryYear = ctx.curY + 1
        XCTAssertTrue(vm.isExpiryValid)
    }

    // (c) previous year, December → expired (yearYY < currentYY).
    func test_isExpiryValid_previousYearDecember_isFalse() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = 12
        vm.expiryYear = ctx.curY - 1
        XCTAssertFalse(vm.isExpiryValid)
    }

    // (d) previous calendar month → expired. Computed via byAdding .month -1 so the
    // January→December year-wrap is handled correctly regardless of when this runs.
    func test_isExpiryValid_previousMonth_isFalse() {
        let ctx = calNow
        let prevDate = ctx.cal.date(byAdding: .month, value: -1, to: ctx.now)!
        let prevM = ctx.cal.component(.month, from: prevDate)
        let prevY = ctx.cal.component(.year, from: prevDate)
        let vm = makeVM()
        vm.expiryMonth = prevM
        vm.expiryYear = prevY
        XCTAssertFalse(vm.isExpiryValid)
    }

    // (e) month 0, future year → invalid ("%02d" → "00", month < 1 rejected).
    func test_isExpiryValid_monthZero_isFalse() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = 0
        vm.expiryYear = ctx.curY + 1
        XCTAssertFalse(vm.isExpiryValid)
    }

    // (f) month 13, future year → invalid (month > 12 rejected).
    func test_isExpiryValid_monthThirteen_isFalse() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = 13
        vm.expiryYear = ctx.curY + 1
        XCTAssertFalse(vm.isExpiryValid)
    }

    // Default state: fresh VM defaults expiryMonth/expiryYear to current month/year.
    func test_isExpiryValid_freshlyInitializedVM_isTrue() {
        let vm = makeVM()
        XCTAssertTrue(vm.isExpiryValid)
    }

    // validateExpiry() writes errors.expiryDate. Valid combo → empty.
    func test_validateExpiry_validCombo_leavesErrorEmpty() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = ctx.curM
        vm.expiryYear = ctx.curY
        vm.validateExpiry()
        XCTAssertTrue(vm.errors.expiryDate.isEmpty)
    }

    // validateExpiry() writes errors.expiryDate. Invalid combo (month 13) → non-empty.
    func test_validateExpiry_invalidMonth_setsError() {
        let ctx = calNow
        let vm = makeVM()
        vm.expiryMonth = 13
        vm.expiryYear = ctx.curY + 1
        vm.validateExpiry()
        XCTAssertFalse(vm.errors.expiryDate.isEmpty)
    }
}
