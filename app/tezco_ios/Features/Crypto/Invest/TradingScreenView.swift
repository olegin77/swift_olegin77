import SwiftUI

struct TradingScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = TradingViewModel()

    @State private var showDeposit  = false
    @State private var showOrders   = false
    @State private var showWithdraw = false

    var body: some View {
        TradingView(
            viewModel:      viewModel,
            showBackButton: false,
            onDeposit:      { showDeposit  = true },
            onOrders:       { showOrders   = true },
            onWithdraw:     { showWithdraw = true }
        )
        .enableSwipeBack()
        .navigationDestination(isPresented: $showDeposit)  { TradingDepositView(viewModel: viewModel) }
        .navigationDestination(isPresented: $showOrders)   { TradingOrderView(viewModel: viewModel) }
        .navigationDestination(isPresented: $showWithdraw) { TradingWithdrawalView(viewModel: viewModel) }
        .onAppear  { viewModel.onAppear(); AppTheme.shared.resumeAnimation() }
        .onDisappear { viewModel.stopPriceRefresh() }
        .onChange(of: showDeposit)  { _, v in AppState.shared.isTabBarHidden = v; if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showOrders)   { _, v in AppState.shared.isTabBarHidden = v; if !v { AppTheme.shared.resumeAnimation() } }
        .onChange(of: showWithdraw) { _, v in AppState.shared.isTabBarHidden = v; if !v { AppTheme.shared.resumeAnimation() } }
    }
}
