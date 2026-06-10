import Foundation

struct APIConfig {
    static let baseURL = "https://back.sitpool.org/customer"
    static let timeout: TimeInterval = 30.0
    static let debug = true // Set to false in production
}

enum APIEndpoint {
    // Auth
    case signup
    case verifyOTP
    case verifyPassword
    case refreshToken
    
    // Accounts
    case accounts
    case account(String)
    case accountBalance(String)
    case propertySettings
    
    // Deposits
    case deposits
    case deposit(String)
    case depositPin(String)
    
    // Transfers
    case transfers
    case transfer(String)
    case transferPin(String)
    
    // Payments
    case payments
    case payment(String)
    
    // Withdrawals
    case withdrawals
    case withdrawal(String)
    
    // Users
    case userProfile
    
    // Devices
    case devices
    case deleteDevice(String)
    case deleteAllDevices
    
    // Storage
    case storageUpload

    // Trading
    case tradingWallets
    case tradingDeposits
    case tradingOrders
    case tradingOrder(String)
    case tradingWithdrawals
    case tradingCurrencies
    case tradingCandles
    case tradingTicker

    var path: String {
        switch self {
        case .signup:
            return "/auth/signup"
        case .verifyOTP:
            return "/auth/verify-otp"
        case .verifyPassword:
            return "/auth/verify-password"
        case .refreshToken:
            return "/auth/refresh-token"
        case .accounts:
            return "/accounts"
        case .account(let id):
            return "/accounts/\(id)"
        case .accountBalance(let id):
            return "/accounts/\(id)/balance"
        case .propertySettings:
            return "/property-settings"
        case .deposits:
            return "/deposits"
        case .deposit(let id):
            return "/deposits/\(id)"
        case .depositPin(let id):
            return "/deposits/\(id)/pin"
        case .transfers:
            return "/transfers"
        case .transfer(let id):
            return "/transfers/\(id)"
        case .transferPin(let id):
            return "/transfers/\(id)/pin"
        case .payments:
            return "/payments"
        case .payment(let id):
            return "/payments/\(id)"
        case .withdrawals:
            return "/withdrawals"
        case .withdrawal(let id):
            return "/withdrawals/\(id)"
        case .userProfile:
            return "/users/profile"
        case .devices:
            return "/devices"
        case .deleteDevice(let id):
            return "/devices/\(id)"
        case .deleteAllDevices:
            return "/devices/all"
        case .storageUpload:
            return "/storage/upload"
        case .tradingWallets:
            return "/trading/wallets"
        case .tradingDeposits:
            return "/trading/deposits"
        case .tradingOrders:
            return "/trading/orders"
        case .tradingOrder(let id):
            return "/trading/orders/\(id)"
        case .tradingWithdrawals:
            return "/trading/withdrawals"
        case .tradingCurrencies:
            return "/trading/currencies"
        case .tradingCandles:
            return "/trading/candles"
        case .tradingTicker:
            return "/trading/ticker"
        }
    }
    
    /// Returns false for endpoints that must work before account activation
    /// (auth, account creation/status, file upload for KYC).
    var requiresActivation: Bool {
        switch self {
        case .signup, .verifyOTP, .verifyPassword, .refreshToken,
             .accounts, .account, .storageUpload, .propertySettings, .userProfile:
            return false
        default:
            return true
        }
    }

    var fullURL: String {
        return APIConfig.baseURL + path
    }
}
