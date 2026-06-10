import SwiftUI

struct TradingCandleChartView: View {
    @ObservedObject var viewModel: TradingViewModel
    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color      { colorScheme == .dark ? .white : Color(hex: "#0E0E0E") }
    private var sub: Color      { colorScheme == .dark ? Color.white.opacity(0.45) : Color(hex: "#0E0E0E").opacity(0.45) }
    private var axisColor: Color { colorScheme == .dark ? Color.white.opacity(0.3) : Color(hex: "#98989A") }
    private var green: Color    { Color(hex: "#02C173") }
    private var red: Color      { Color(hex: "#E11A38") }
    private var gridLine: Color { colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.06) }
    private var positiveGreen: Color { Color(hex: "#2BA859") }
    private var cardBg: Color   { colorScheme == .dark ? Color(hex: "#1A1A1A") : Color(hex: "#FFFFFF") }

    private let displayIntervals: [CandleBarInterval] = [.oneHour, .fourHour, .oneDay, .oneWeek, .oneMonth, .threeMonth]
    @State private var showPairPicker = false
    @State private var showCandleChart = false
    @State private var selectedCandleIndex: Int? = nil

    var body: some View {
        chartCard
    }

    // MARK: - Interval selector

    private var intervalSelector: some View {
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(displayIntervals, id: \.self) { interval in
                    let selected = viewModel.candleInterval == interval
                    Button {
                        viewModel.changeCandleInterval(interval)
                    } label: {
                        Text(shortLabel(for: interval))
                            .font(.custom("Onest", size: 12).weight(selected ? .semibold : .regular))
                            .foregroundStyle(selected ? ink : sub)
                            .frame(minWidth: 32, minHeight: 28)
                            .background {
                                if selected {
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .fill(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.07))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .animation(.easeInOut(duration: 0.15), value: selected)
                }
            }

            Spacer()

            HStack(spacing: 0) {
                chartTypeButton(isCandle: false)
                chartTypeButton(isCandle: true)
            }
            .padding(3)
            .background(colorScheme == .dark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
    }

    private func chartTypeButton(isCandle: Bool) -> some View {
        let selected = showCandleChart == isCandle
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) { showCandleChart = isCandle }
        } label: {
            Image(systemName: isCandle ? "chart.bar.fill" : "chart.line.uptrend.xyaxis")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(selected ? ink : sub)
                .frame(width: 28, height: 22)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(colorScheme == .dark ? Color.white.opacity(0.13) : Color.black.opacity(0.08))
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private func shortLabel(for interval: CandleBarInterval) -> String {
        switch interval {
        case .oneHour:    return "1H"
        case .fourHour:   return "4H"
        case .oneDay:     return "D"
        case .oneWeek:    return "W"
        case .oneMonth:   return "M"
        case .threeMonth: return "3M"
        default:          return interval.label
        }
    }

    // MARK: - Chart card

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
                .padding(.bottom, 16)

            tickerSection
                .padding(.bottom, 16)

            intervalSelector
                .padding(.bottom, 12)

            chartBody
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .glassSurface(.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .sheet(isPresented: $showPairPicker) {
            pairPickerSheet
        }
        .onChange(of: viewModel.candles.count) { selectedCandleIndex = nil }
        .onChange(of: showCandleChart) { selectedCandleIndex = nil }
    }

    // MARK: - Ticker section

    @ViewBuilder
    private var tickerSection: some View {
        if let ticker = viewModel.ticker {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(formatPrice(ticker.last))
                            .font(.custom("Onest", size: 24).weight(.medium))
                            .foregroundStyle(ink)
                            .kerning(-0.48)

                        HStack(spacing: 12) {
                            if let pct = viewModel.tickerPriceChange {
                                Text(String(format: "%+.2f%%", pct))
                                    .font(.custom("Onest", size: 12).weight(.medium))
                                    .foregroundStyle(pct >= 0 ? positiveGreen : red)
                            }

                            HStack(spacing: 6) {
                                Text("trading.chart.24hChange".localized)
                                    .font(.custom("Onest", size: 12).weight(.medium))
                                    .foregroundStyle(sub)

                                Button {
                                    UIPasteboard.general.string = ticker.last
                                } label: {
                                    Image(systemName: "doc.on.doc")
                                        .resizable()
                                        .frame(width: 14, height: 14)
                                        .foregroundStyle(ink)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        tickerRow(label: "trading.chart.open24h".localized, value: formatPrice(ticker.open24h))
                        tickerRow(label: "trading.chart.high24h".localized, value: formatPrice(ticker.high24h))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 12) {
                    tickerRow(label: "trading.chart.low24h".localized,  value: formatPrice(ticker.low24h))
                    tickerRow(label: "trading.chart.ask".localized,      value: formatPrice(ticker.askPx))
                    tickerRow(label: "trading.chart.bid".localized,      value: formatPrice(ticker.bidPx))
                    tickerRow(label: "trading.chart.vol24h".localized,  value: formatVolume(ticker.vol24h))
                    tickerRow(label: "trading.chart.volCcy".localized,  value: formatVolume(ticker.volCcy24h))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else if viewModel.isLoadingTicker {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.04))
                .frame(height: 89)
        }
    }

    private func tickerRow(label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.custom("Onest", size: 12))
                .foregroundStyle(sub)
            Spacer(minLength: 4)
            Text(value)
                .font(.custom("Onest", size: 12))
                .foregroundStyle(ink)
        }
    }

    private func formatPrice(_ raw: String?) -> String {
        guard let s = raw, let n = Double(s) else { return "—" }
        return n.formatted(.number.precision(.fractionLength(2)))
    }

    private func formatVolume(_ raw: String?) -> String {
        guard let s = raw, let n = Double(s) else { return "—" }
        switch n {
        case 1_000_000_000...: return String(format: "%.2fB", n / 1_000_000_000)
        case 1_000_000...:     return String(format: "%.2fM", n / 1_000_000)
        case 1_000...:         return String(format: "%.2fK", n / 1_000)
        default:               return String(format: "%.2f", n)
        }
    }

    // MARK: - Pair picker sheet

    @ViewBuilder
    private var pairPickerSheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(sub.opacity(0.35))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            HStack(spacing: 0) {
                VStack(alignment: .center, spacing: 4) {
                    Text("trading.chart.base".localized)
                        .font(.custom("Onest", size: 11).weight(.medium))
                        .foregroundStyle(sub)
                    Text(viewModel.candleTarget)
                        .font(.custom("Onest", size: 22).weight(.semibold))
                        .foregroundStyle(ink)
                }
                .frame(maxWidth: .infinity)

                Button {
                    viewModel.changePair(source: viewModel.candleTarget, target: viewModel.candleSource)
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#025D60").opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color(hex: "#025D60"))
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .center, spacing: 4) {
                    Text("trading.chart.quote".localized)
                        .font(.custom("Onest", size: 11).weight(.medium))
                        .foregroundStyle(sub)
                    Text(viewModel.candleSource)
                        .font(.custom("Onest", size: 22).weight(.semibold))
                        .foregroundStyle(ink)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)

            Divider().opacity(0.12)

            currencySection(
                title: "trading.chart.base".localized,
                currencies: availableBases,
                selected: viewModel.candleTarget
            ) { ccy in
                viewModel.changePair(source: viewModel.candleSource, target: ccy)
            }
            .padding(.top, 20)

            currencySection(
                title: "trading.chart.quote".localized,
                currencies: availableQuotes,
                selected: viewModel.candleSource
            ) { ccy in
                viewModel.changePair(source: ccy, target: viewModel.candleTarget)
            }
            .padding(.top, 16)

            Spacer()
        }
        .presentationDetents([.height(340)])
        .presentationDragIndicator(.hidden)
        .presentationBackground(colorScheme == .dark ? Color(hex: "#141414") : Color(hex: "#F5F5F5"))
    }

    private func currencySection(
        title: String,
        currencies: [String],
        selected: String,
        onSelect: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.custom("Onest", size: 11).weight(.semibold))
                .foregroundStyle(sub)
                .textCase(.uppercase)
                .kerning(0.5)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(currencies, id: \.self) { ccy in
                        let isSelected = selected.uppercased() == ccy.uppercased()
                        Button { onSelect(ccy) } label: {
                            Text(ccy)
                                .font(.custom("Onest", size: 14).weight(.semibold))
                                .foregroundStyle(isSelected ? .white : ink)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .background {
                                    if isSelected {
                                        Capsule().fill(Color(hex: "#025D60"))
                                    } else {
                                        Capsule().fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.07))
                                    }
                                }
                                .overlay {
                                    if isSelected {
                                        Capsule().strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .animation(.easeInOut(duration: 0.15), value: isSelected)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var uniqueCurrencies: [String] {
        var seen = Set<String>()
        let all = viewModel.currencies.map { $0.ccy }
        let deduped = all.filter { seen.insert($0.uppercased()).inserted }
        return deduped.isEmpty ? ["BTC", "ETH", "SOL", "BNB", "USDT", "USDC"] : deduped
    }

    private var availableBases: [String] {
        uniqueCurrencies.filter { $0.uppercased() != viewModel.candleSource.uppercased() }
    }
    private var availableQuotes: [String] {
        uniqueCurrencies.filter { $0.uppercased() != viewModel.candleTarget.uppercased() }
    }

    // MARK: - Header row

    private var headerRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Button { showPairPicker = true } label: {
                HStack(spacing: 6) {
                    Text(viewModel.candleTarget)
                        .font(.custom("Onest", size: 16).weight(.bold))
                        .foregroundStyle(ink)
                    Text("/")
                        .font(.custom("Onest", size: 14).weight(.regular))
                        .foregroundStyle(sub)
                    Text(viewModel.candleSource)
                        .font(.custom("Onest", size: 16).weight(.regular))
                        .foregroundStyle(sub)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(sub)
                        .padding(.leading, 2)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(colorScheme == .dark ? Color.white.opacity(0.07) : Color.black.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)

            Spacer()

            if let price = viewModel.candleLastPrice {
                Text(price.formatted(.number.precision(.fractionLength(2))))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ink)
            }

            if let change = viewModel.candlePriceChange {
                Text(String(format: "%+.2f%%", change))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(change >= 0 ? green : red)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 7)
                    .background((change >= 0 ? green : red).opacity(0.12))
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Chart body

    @ViewBuilder
    private var chartBody: some View {
        if viewModel.isLoadingCandles {
            candlesSkeleton
        } else if viewModel.candles.isEmpty {
            emptyState
        } else if showCandleChart {
            candlestickChart
        } else {
            tradingLineChart
        }
    }

    private func fmtPrice(_ v: Double) -> String {
        switch abs(v) {
        case 10_000...: return String(format: "%.0f", v)
        case 100...:    return String(format: "%.1f", v)
        case 1...:      return String(format: "%.2f", v)
        case 0.01...:   return String(format: "%.4f", v)
        default:        return String(format: "%.6f", v)
        }
    }

    // MARK: - Line chart

    private var tradingLineChart: some View {
        let candles  = viewModel.candles
        let prices   = candles.map { $0.close }
        let rawLo    = prices.min() ?? 0
        let rawHi    = prices.max() ?? 1
        let span     = rawHi - rawLo
        let pad      = max(span * 0.08, rawHi * 0.001, 0.5)
        let lo       = rawLo - pad
        let hi       = rawHi + pad
        let range    = hi - lo

        let isPositive = (prices.last ?? 0) >= (prices.first ?? 0)
        let lineColor  = isPositive ? green : red
        let glColor    = gridLine
        let sColor     = sub
        let aColor     = axisColor
        let isDark     = colorScheme == .dark

        let rowCount = 5
        let xCount   = 5
        let yAxisW: CGFloat = 60
        let hPad: CGFloat   = 6
        let interval = viewModel.candleInterval
        let selIdx   = selectedCandleIndex

        return VStack(spacing: 0) {
            // OHLC tooltip strip
            HStack(spacing: 8) {
                if let idx = selIdx, idx < candles.count {
                    let c = candles[idx]
                    Text(c.timestamp, format: interval.axisFormat)
                        .font(.system(size: 10, weight: .medium).monospacedDigit())
                        .foregroundStyle(sColor)
                    Text(fmtPrice(c.close))
                        .font(.system(size: 11, weight: .bold).monospacedDigit())
                        .foregroundStyle(lineColor)
                } else {
                    Text(" ")
                        .font(.system(size: 10))
                }
            }
            .frame(height: 18, alignment: .leading)
            .padding(.bottom, 6)

            HStack(alignment: .top, spacing: 0) {
                // Main chart canvas
                Canvas { ctx, size in
                    guard range > 0, candles.count > 1 else { return }

                    // Grid rows
                    for i in 0..<rowCount {
                        let yy = size.height * CGFloat(i) / CGFloat(rowCount - 1)
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: yy))
                        p.addLine(to: CGPoint(x: size.width, y: yy))
                        ctx.stroke(p, with: .color(glColor),
                                   style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                    }

                    let count = candles.count

                    func pt(_ i: Int) -> CGPoint {
                        let x = size.width * CGFloat(i) / CGFloat(count - 1)
                        let y = size.height * CGFloat(1 - (candles[i].close - lo) / range)
                        return CGPoint(x: x, y: y)
                    }

                    // Gradient fill
                    var fill = Path()
                    fill.move(to: CGPoint(x: 0, y: size.height))
                    fill.addLine(to: pt(0))
                    for i in 1..<count { fill.addLine(to: pt(i)) }
                    fill.addLine(to: CGPoint(x: size.width, y: size.height))
                    fill.closeSubpath()
                    ctx.fill(fill, with: .color(lineColor.opacity(0.10)))

                    // Line
                    var line = Path()
                    line.move(to: pt(0))
                    for i in 1..<count { line.addLine(to: pt(i)) }
                    ctx.stroke(line, with: .color(lineColor), lineWidth: 1.5)

                    // Last price dot
                    let last = pt(count - 1)
                    ctx.fill(Path(ellipseIn: CGRect(x: last.x - 3, y: last.y - 3, width: 6, height: 6)),
                             with: .color(lineColor))

                    // Crosshair
                    if let idx = selIdx, idx < count {
                        let cp = pt(idx)

                        var vLine = Path()
                        vLine.move(to: CGPoint(x: cp.x, y: 0))
                        vLine.addLine(to: CGPoint(x: cp.x, y: size.height))
                        ctx.stroke(vLine, with: .color(lineColor.opacity(0.5)),
                                   style: StrokeStyle(lineWidth: 1, dash: [4, 3]))

                        var hLine = Path()
                        hLine.move(to: CGPoint(x: 0, y: cp.y))
                        hLine.addLine(to: CGPoint(x: size.width, y: cp.y))
                        ctx.stroke(hLine, with: .color(lineColor.opacity(0.3)),
                                   style: StrokeStyle(lineWidth: 1, dash: [4, 3]))

                        ctx.fill(Path(ellipseIn: CGRect(x: cp.x - 5, y: cp.y - 5, width: 10, height: 10)),
                                 with: .color(lineColor))
                        ctx.fill(Path(ellipseIn: CGRect(x: cp.x - 3, y: cp.y - 3, width: 6, height: 6)),
                                 with: .color(isDark ? Color(hex: "#1A1A1A") : .white))
                    }
                }
                .frame(maxWidth: .infinity)
                .overlay(dragOverlay(candles: candles, isCandle: false))

                // Y-axis labels
                VStack(alignment: .trailing, spacing: 0) {
                    ForEach(0..<rowCount, id: \.self) { i in
                        let price = hi - range * Double(i) / Double(rowCount - 1)
                        Text(fmtPrice(price))
                            .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(sColor)
                            .lineLimit(1)
                        if i < rowCount - 1 { Spacer(minLength: 0) }
                    }
                }
                .frame(width: yAxisW)
                .padding(.leading, hPad)
            }
            .frame(height: 220)

            // X-axis
            HStack(spacing: 0) {
                Canvas { ctx, size in
                    guard candles.count > 1 else { return }
                    let count = candles.count
                    for i in 0..<xCount {
                        let idx = (count - 1) * i / max(1, xCount - 1)
                        let cx  = size.width * CGFloat(idx) / CGFloat(count - 1)
                        let label = Text(candles[idx].timestamp, format: interval.axisFormat)
                            .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                            .foregroundColor(aColor)
                        ctx.draw(label, at: CGPoint(x: cx, y: 7))
                    }
                }
                .frame(maxWidth: .infinity)
                Color.clear.frame(width: yAxisW + hPad)
            }
            .frame(height: 18)
            .padding(.top, 4)
        }
    }

    // MARK: - Candlestick chart

    private var candlestickChart: some View {
        let candles  = viewModel.candles
        let prices   = candles.flatMap { [$0.high, $0.low] }
        let rawLo    = prices.min() ?? 0
        let rawHi    = prices.max() ?? 1
        let span     = rawHi - rawLo
        let pad      = max(span * 0.08, rawHi * 0.001, 0.5)
        let lo       = rawLo - pad
        let hi       = rawHi + pad
        let range    = hi - lo

        let volumes  = candles.map { $0.volume }
        let maxVol   = volumes.max() ?? 1

        let gColor   = green
        let rColor   = red
        let glColor  = gridLine
        let sColor   = sub
        let aColor   = axisColor
        let isDark   = colorScheme == .dark

        let rowCount = 5
        let xCount   = 5
        let yAxisW: CGFloat = 60
        let hPad: CGFloat   = 6
        let volH: CGFloat   = 44
        let interval = viewModel.candleInterval
        let selIdx   = selectedCandleIndex

        return VStack(spacing: 0) {
            // OHLC strip
            HStack(spacing: 8) {
                if let idx = selIdx, idx < candles.count {
                    let c = candles[idx]
                    let color = c.isBullish ? gColor : rColor
                    Group {
                        ohlcTag("O", fmtPrice(c.open), sColor)
                        ohlcTag("H", fmtPrice(c.high), color)
                        ohlcTag("L", fmtPrice(c.low),  color)
                        ohlcTag("C", fmtPrice(c.close), color)
                    }
                    Spacer()
                    Text(c.timestamp, format: interval.axisFormat)
                        .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                        .foregroundStyle(sColor)
                } else {
                    Text(" ").font(.system(size: 10))
                }
            }
            .frame(height: 18, alignment: .leading)
            .padding(.bottom, 6)

            HStack(alignment: .top, spacing: 0) {
                // Candle canvas
                Canvas { ctx, size in
                    guard range > 0, candles.count > 0 else { return }

                    // Grid
                    for i in 0..<rowCount {
                        let yy = size.height * CGFloat(i) / CGFloat(rowCount - 1)
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: yy))
                        p.addLine(to: CGPoint(x: size.width, y: yy))
                        ctx.stroke(p, with: .color(glColor),
                                   style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                    }

                    let count = candles.count
                    let slotW = size.width / CGFloat(count)
                    let bodyW = max(2, min(slotW * 0.65, 16))
                    let wickW: CGFloat = max(1, bodyW * 0.12)

                    for (i, c) in candles.enumerated() {
                        let isSel      = selIdx == i
                        let baseColor  = c.isBullish ? gColor : rColor
                        let alpha: Double = selIdx == nil ? 1.0 : (isSel ? 1.0 : 0.25)
                        let drawColor  = baseColor.opacity(alpha)

                        let cx = slotW * (CGFloat(i) + 0.5)
                        let yH = size.height * CGFloat(1 - (c.high  - lo) / range)
                        let yL = size.height * CGFloat(1 - (c.low   - lo) / range)
                        let yO = size.height * CGFloat(1 - (c.open  - lo) / range)
                        let yC = size.height * CGFloat(1 - (c.close - lo) / range)

                        // Wick
                        var wick = Path()
                        wick.move(to: CGPoint(x: cx, y: yH))
                        wick.addLine(to: CGPoint(x: cx, y: yL))
                        ctx.stroke(wick, with: .color(drawColor), lineWidth: wickW)

                        // Body
                        let bw      = isSel ? bodyW * 1.1 : bodyW
                        let bodyTop = min(yO, yC)
                        let bodyH   = max(1.5, abs(yC - yO))
                        let bodyRect = CGRect(x: cx - bw / 2, y: bodyTop, width: bw, height: bodyH)

                        if c.isBullish {
                            // Hollow bullish body with fill
                            ctx.fill(Path(bodyRect), with: .color(baseColor.opacity(alpha * 0.25)))
                            ctx.stroke(Path(bodyRect), with: .color(drawColor), lineWidth: 1)
                        } else {
                            ctx.fill(Path(bodyRect), with: .color(drawColor))
                        }
                    }

                    // Last price dashed line
                    if let last = candles.last {
                        let yLast = size.height * CGFloat(1 - (last.close - lo) / range)
                        var priceLine = Path()
                        priceLine.move(to: CGPoint(x: 0, y: yLast))
                        priceLine.addLine(to: CGPoint(x: size.width, y: yLast))
                        let priceColor = last.isBullish ? gColor : rColor
                        ctx.stroke(priceLine, with: .color(priceColor.opacity(0.4)),
                                   style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))
                    }

                    // Crosshair
                    if let idx = selIdx, idx < count {
                        let c  = candles[idx]
                        let cx = slotW * (CGFloat(idx) + 0.5)
                        let yC = size.height * CGFloat(1 - (c.close - lo) / range)
                        let crossColor = c.isBullish ? gColor : rColor

                        var vLine = Path()
                        vLine.move(to: CGPoint(x: cx, y: 0))
                        vLine.addLine(to: CGPoint(x: cx, y: size.height))
                        ctx.stroke(vLine, with: .color(crossColor.opacity(0.5)),
                                   style: StrokeStyle(lineWidth: 1, dash: [4, 3]))

                        var hLine = Path()
                        hLine.move(to: CGPoint(x: 0, y: yC))
                        hLine.addLine(to: CGPoint(x: size.width, y: yC))
                        ctx.stroke(hLine, with: .color(crossColor.opacity(0.3)),
                                   style: StrokeStyle(lineWidth: 1, dash: [4, 3]))

                        // Price tag background on right edge
                        let tagW: CGFloat = 52
                        let tagH: CGFloat = 16
                        let tagRect = CGRect(x: size.width - tagW, y: yC - tagH / 2, width: tagW, height: tagH)
                        let rounded = RoundedRectangle(cornerRadius: 3, style: .continuous)
                        let path = rounded.path(in: tagRect)
                        ctx.fill(path, with: .color(crossColor))
                    }
                }
                .frame(maxWidth: .infinity)
                .overlay(dragOverlay(candles: candles, isCandle: true))

                // Y-axis with current price tag
                VStack(alignment: .trailing, spacing: 0) {
                    ForEach(0..<rowCount, id: \.self) { i in
                        let price = hi - range * Double(i) / Double(rowCount - 1)
                        Text(fmtPrice(price))
                            .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(sColor)
                            .lineLimit(1)
                        if i < rowCount - 1 { Spacer(minLength: 0) }
                    }
                }
                .frame(width: yAxisW)
                .padding(.leading, hPad)
            }
            .frame(height: 220)

            // Volume bars
            HStack(alignment: .top, spacing: 0) {
                Canvas { ctx, size in
                    guard maxVol > 0, candles.count > 0 else { return }
                    let count = candles.count
                    let slotW = size.width / CGFloat(count)
                    let barW  = max(1.5, min(slotW * 0.65, 16))

                    for (i, c) in candles.enumerated() {
                        let isSel = selIdx == i
                        let alpha: Double = selIdx == nil ? 1.0 : (isSel ? 1.0 : 0.25)
                        let color = (c.isBullish ? gColor : rColor).opacity(alpha * 0.6)
                        let cx    = slotW * (CGFloat(i) + 0.5)
                        let barH  = size.height * CGFloat(c.volume / maxVol)
                        let rect  = CGRect(x: cx - barW / 2, y: size.height - barH, width: barW, height: barH)
                        ctx.fill(Path(rect), with: .color(color))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Volume axis label
                VStack(alignment: .trailing) {
                    Spacer()
                    Text("VOL")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(sColor.opacity(0.5))
                        .kerning(0.5)
                }
                .frame(width: yAxisW)
                .padding(.leading, hPad)
            }
            .frame(height: volH)
            .padding(.top, 4)

            // X-axis
            HStack(spacing: 0) {
                Canvas { ctx, size in
                    guard candles.count > 1 else { return }
                    let count = candles.count
                    let slotW = size.width / CGFloat(count)
                    for i in 0..<xCount {
                        let idx = (count - 1) * i / max(1, xCount - 1)
                        let cx  = slotW * (CGFloat(idx) + 0.5)
                        let label = Text(candles[idx].timestamp, format: interval.axisFormat)
                            .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                            .foregroundColor(aColor)
                        ctx.draw(label, at: CGPoint(x: cx, y: 7))
                    }
                }
                .frame(maxWidth: .infinity)
                Color.clear.frame(width: yAxisW + hPad)
            }
            .frame(height: 18)
            .padding(.top, 2)
        }
    }

    private func ohlcTag(_ label: String, _ value: String, _ valueColor: Color) -> some View {
        HStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(sub)
            Text(value)
                .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                .foregroundStyle(valueColor)
        }
    }

    private func dragOverlay(candles: [CandleBar], isCandle: Bool) -> some View {
        GeometryReader { geo in
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard candles.count > 0 else { return }
                            let idx: Int
                            if isCandle {
                                let slotW = geo.size.width / CGFloat(candles.count)
                                idx = Int(value.location.x / slotW)
                            } else {
                                let ratio = value.location.x / geo.size.width
                                idx = Int((ratio * CGFloat(candles.count - 1)).rounded())
                            }
                            selectedCandleIndex = max(0, min(candles.count - 1, idx))
                        }
                        .onEnded { _ in selectedCandleIndex = nil }
                )
        }
    }

    // MARK: - States

    private var candlesSkeleton: some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(0..<30, id: \.self) { i in
                    let h = CGFloat([0.4, 0.6, 0.8, 0.5, 0.7, 0.9, 0.3, 0.65, 0.75, 0.5][i % 10])
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.05))
                        .frame(maxWidth: .infinity)
                        .frame(height: 200 * h)
                }
            }
            .frame(height: 200)
            .overlay(ProgressView().tint(sub))
        }
        .frame(height: 304)
    }

    private var emptyState: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(colorScheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.03))
            .frame(height: 304)
            .overlay(
                VStack(spacing: 8) {
                    if let err = viewModel.candleError {
                        Text(err)
                            .font(.system(size: 12))
                            .foregroundStyle(red.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                    } else {
                        Text("trading.chart.noData".localized)
                            .font(.system(size: 13))
                            .foregroundStyle(sub)
                    }
                    Button("trading.chart.retry".localized) {
                        Task { await viewModel.loadCandles() }
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: "#025D60"))
                }
            )
    }
}
