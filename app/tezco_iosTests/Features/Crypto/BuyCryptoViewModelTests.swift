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
}
