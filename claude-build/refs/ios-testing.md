# iOS Testing — XCTest + Coverage

Companion to `Skill: xctest-coverage`.

## ViewModel test shape

```swift
@MainActor
final class BalanceViewModelTests: XCTestCase {
    func test_load_success_setsLoadedState() async {
        let mock = MockBalanceService(result: .success(.init(amount: Decimal(string: "1234.56")!)))
        let sut = BalanceViewModel(service: mock)

        await sut.load()

        XCTAssertEqual(sut.state, .loaded)
        XCTAssertEqual(sut.balance, Decimal(string: "1234.56"))
    }

    func test_load_401_triggersRefreshThenRetry() async { /* ... */ }
    func test_refreshFailure_signsOut() async { /* assert AppState.signOut path */ }
}
```

## Mocks (protocol-first pays off)

```swift
final class MockBalanceService: BalanceServicing {
    var result: Result<Balance, Error>
    private(set) var callCount = 0
    init(result: Result<Balance, Error>) { self.result = result }
    func fetchBalance() async throws -> Balance {
        callCount += 1
        return try result.get()
    }
}
```

## What to cover (critical paths ≥80%)
- Auth: login success/failure, token persistence to Keychain, 401-refresh-retry, refresh-failure → signOut.
- Payments: amount validation, `Decimal` parsing of backend strings, confirm/cancel flows.
- Balance: load/empty/error, currency formatting.

## Coverage measurement
```bash
xcodebuild test -scheme <app> \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -enableCodeCoverage YES -resultBundlePath /tmp/tezco.xcresult
xcrun xccov view --report --json /tmp/tezco.xcresult
```

## Rules
- Money asserted with `Decimal`, never float `==`.
- Deterministic: no real network, no sleeps; inject clocks if time matters.
- Never `XCTSkip` to lift coverage. A red test is a finding.
