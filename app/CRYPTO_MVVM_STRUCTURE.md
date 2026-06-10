# Crypto Feature - MVVM Folder Structure

## ✅ Completed

### BuyCrypto
- `Features/Crypto/BuyCrypto/BuyCryptoView.swift` - Thin view
- `Features/Crypto/BuyCrypto/BuyCryptoViewModel.swift` - All business logic
- `ExchangeView` updated to use `BuyCryptoView()`

### Exchange (Already MVVM)
- `Features/Crypto/Exchange/ExchangeView.swift`
- `Features/Crypto/Exchange/ExchangeViewModel.swift`

## 📋 Remaining Screens to Convert

### 1. Swap
**Current:** `Features/Crypto/SwapScreenView.swift`  
**Target:**
- `Features/Crypto/Swap/SwapView.swift`
- `Features/Crypto/Swap/SwapViewModel.swift`

**Logic to move to ViewModel:**
- All `@State` properties → `@Published` in ViewModel
- `loadInitial()`, `handleContinue()`, `handleSelectSenderType()`, `handleCardNumberChange()`, `handleExpiryDateChange()`, `handleAmountChange()`, `handleCopyAddress()`, `handleUseMyTronAddress()` → ViewModel methods
- Service calls (`accountService`, `transferService`) → ViewModel
- `TransferPinContext` creation → ViewModel

### 2. SendCrypto
**Current:** `Features/Crypto/SendCryptoScreenView.swift`  
**Target:**
- `Features/Crypto/SendCrypto/SendCryptoView.swift`
- `Features/Crypto/SendCrypto/SendCryptoViewModel.swift`

**Logic to move:**
- All `@State` properties → `@Published`
- `loadInitial()`, `handleContinue()`, `handleReceiverTypeSelect()`, `handlePurposeSelect()`, validation methods → ViewModel
- Service calls (`accountService`, `paymentService`, `withdrawalService`) → ViewModel

### 3. Invest
**Current:** `Features/Crypto/InvestScreenView.swift`  
**Target:**
- `Features/Crypto/Invest/InvestView.swift`
- `Features/Crypto/Invest/InvestViewModel.swift`

### 4. CryptoHistory
**Current:** `Features/Crypto/CryptoHistoryScreenView.swift`  
**Target:**
- `Features/Crypto/CryptoHistory/CryptoHistoryView.swift`
- `Features/Crypto/CryptoHistory/CryptoHistoryViewModel.swift`

**Note:** Uses `CryptoHistoryModels.swift` (already exists)

### 5. DepositPin
**Current:** `Features/Crypto/DepositPinScreenView.swift`  
**Target:**
- `Features/Crypto/DepositPin/DepositPinView.swift`
- `Features/Crypto/DepositPin/DepositPinViewModel.swift`

**Logic to move:**
- OTP input state (`otpDigits`, `focusedIndex`) → ViewModel
- `handleSubmit()`, `handleOTPChange()` → ViewModel
- Service call (`depositService.confirmDeposit()`) → ViewModel

### 6. TransferPin
**Current:** `Features/Crypto/TransferPinScreenView.swift`  
**Target:**
- `Features/Crypto/TransferPin/TransferPinView.swift`
- `Features/Crypto/TransferPin/TransferPinViewModel.swift`

**Logic to move:**
- Similar to DepositPin (OTP handling, service calls)

## 📁 Final Folder Structure

```
Features/Crypto/
├── BuyCrypto/
│   ├── BuyCryptoView.swift
│   └── BuyCryptoViewModel.swift
├── Swap/
│   ├── SwapView.swift
│   └── SwapViewModel.swift
├── SendCrypto/
│   ├── SendCryptoView.swift
│   └── SendCryptoViewModel.swift
├── Invest/
│   ├── InvestView.swift
│   └── InvestViewModel.swift
├── CryptoHistory/
│   ├── CryptoHistoryView.swift
│   └── CryptoHistoryViewModel.swift
├── DepositPin/
│   ├── DepositPinView.swift
│   └── DepositPinViewModel.swift
├── TransferPin/
│   ├── TransferPinView.swift
│   └── TransferPinViewModel.swift
├── Exchange/
│   ├── ExchangeView.swift
│   └── ExchangeViewModel.swift
├── CryptoModels.swift (shared: DepositPinContext, TransferPinContext)
├── CryptoHistoryModels.swift (existing)
├── CryptoHistoryCardSection.swift (shared UI)
├── CryptoHistoryDetailSheet.swift (shared UI)
├── ExchangeActionButtonsSection.swift (shared UI)
├── ExchangeBalanceCardSection.swift (shared UI)
├── ExchangeTypes.swift (shared types)
└── HistoryFilterSection.swift (shared UI)
```

## 🔄 Update Navigation

After creating each screen's MVVM structure, update `ExchangeView.swift`:

```swift
.navigationDestination(isPresented: $viewModel.showSwap) {
    SwapView()
}
.navigationDestination(isPresented: $viewModel.showSend) {
    SendCryptoView()
}
.navigationDestination(isPresented: $viewModel.showInvest) {
    InvestView()
}
.navigationDestination(isPresented: $viewModel.showFullHistory) {
    CryptoHistoryView(...)
}
```

And update `BuyCryptoView.swift`:
```swift
.navigationDestination(item: $viewModel.depositContext) { ctx in
    DepositPinView(context: ctx)
}
```

## 📝 Pattern for Creating ViewModels

1. **Create ViewModel file** with:
   - `@MainActor final class XxxViewModel: BaseViewModel`
   - All `@State` → `@Published`
   - All service instances (`AccountService.shared`, etc.)
   - All business logic methods (validation, API calls, state updates)

2. **Create thin View file** with:
   - `@StateObject private var viewModel = XxxViewModel()`
   - UI layout only
   - Bind to `viewModel.xxx` properties
   - Call `viewModel.method()` for actions
   - `.onAppear { viewModel.onAppear() }`

3. **Move shared types** (like `DepositPinContext`, `TransferPinContext`) to `CryptoModels.swift`

4. **Update navigation** in parent views to use new `XxxView()` instead of `XxxScreenView()`

5. **Delete old `XxxScreenView.swift`** after migration is complete
