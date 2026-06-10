# HomeView Redesign - Visual Guide & Component Reference

## 📐 Layout Structure

### Full Screen Layout
```
SafeAreaView
├── ScrollView (with pull-to-refresh)
│   └── VStack(spacing: 0)
│       ├── EnhancedBalanceCardSection (height: ~500)
│       └── VStack(spacing: 16)
│           ├── KYCNotificationCard (conditional)
│           ├── QuickActionsGrid
│           └── HorizontalCardsSection
```

## 🎨 Color Palette

### Used Colors
```
Primary Teal:        #025D60 (AppColors.Home.darkTeal)
Orange Accent:       #FF671D (Color(hex: "#FF671D"))
White:               #FFFFFF
Light Gray:          #E0E0E0 (AppColors.lightSkeleton)
Background:          #F6F6F4 (AppColors.appBackground)
Text Primary:        #111827 (AppColors.textPrimary)
Text Secondary:      #6B7280 (AppColors.textSecondary)
```

### Component Backgrounds
| Component | Background | Text |
|-----------|-----------|------|
| EnhancedBalanceCardSection | Teal Gradient | White |
| USDT Balance Card | Teal | White |
| My Cards Card | White | Teal |
| Exchange Card | White | Teal |
| Cashback Card | Orange | White |
| Add Account Card | White | Teal |
| TRON Wallet Card | Beige/Light | Teal |

## 📏 Sizing Guidelines

### Heights
```
EnhancedBalanceCardSection:    ~500 pt
    Header:                    ~100 pt
    Greeting:                  ~60 pt
    Balance:                   ~120 pt
    Wallet Cards:              ~140 pt

QuickActionCard:               130 pt
HorizontalCardSection Cards:   140 pt
KYCNotificationCard:           ~60 pt
```

### Widths
```
Screen Width:                  Full
Padding (horizontal):          16 pt
Card Width (horizontal):       ~240-250 pt
Avatar Circle:                 42 x 42 pt
Icon Size:                     16-28 pt
```

## 🔤 Typography

### Font Stack
```
Primary Font:    Urbanist
     Sizes:      10, 12, 13, 14, 16, 18, 20, 24, 28, 40 pt
     Weights:    .regular, .medium, .semibold, .bold

System Font:     SF Symbols (for icons)
     Sizes:      16, 18, 20, 24, 28 pt
```

### Text Styles
```
Header Title:         18pt Bold White
Greeting Label:       12pt Regular White (70% opacity)
Greeting Name:        14pt Semibold White
Balance Label:        14pt Medium White (90% opacity)
Balance Amount:       40pt Bold White
Currency:             20pt Regular White (60% opacity)
Badge:                12pt Medium White
Card Title:           14pt Semibold
Card Label:           13pt Medium (70% opacity)
Card Value:           16pt Bold
Small Text:           12pt Regular
```

## 🎯 Component Details

### 1. EnhancedBalanceCardSection

#### Header Section (Top)
- Logo: "Tezco" - 18pt bold white
- Search: SF Symbol magnifyingglass - 16pt
- Padding: 20px horizontal, 60pt top, 20pt bottom

#### Greeting Section
- Avatar Circle: 42x42, white border (1pt), white 20% fill
- Initials: 16pt semibold (AB for example)
- Labels: "Good morning" (12pt, 70% opacity) / "Welcome back" (14pt semibold)
- Padding: 20px horizontal, 24pt bottom

#### Balance Display
- Icon: SF Symbol wallet.pass - 18pt
- Label: "home.totalBalance" - 14pt medium
- Amount: 40pt bold white / 20pt medium currency
- Badge: "+0.0%" - 12pt medium, white 10% background
- Padding: 20px horizontal, 20pt bottom

#### Horizontal Wallet Cards (Bottom)
- Scroll: Horizontal, no scroll indicators
- Cards: 112-240pt wide
- Padding: 20px horizontal, 20pt bottom

**Add Card Button:**
- Width: 112pt
- Height: 140pt
- Border: Dashed, white 30% opacity
- Icon: "+" - 28pt light
- Text: "Add Card" - 12pt semibold, white

**TRON Wallet Card:**
- Width: 240pt
- Height: 140pt
- Background: Cyan 10% opacity
- Content:
  - Header: "TRON Wallet" + checkmark icon
  - Balance: Amount (24pt) + Currency (12pt)
  - Footer: Masked address (12pt, 70% opacity)
- Padding: 16pt

### 2. QuickActionsGrid

#### Layout
- 2 Rows x 2 Columns
- Gap between items: 8pt
- Total gap = 16pt (8 left + 8 right)

#### Row 1
**USDT Balance Card (Left)**
- Background: Teal (#025D60)
- Icon: banknote - 20pt
- Title: "USDT Balance" - 13pt medium (70% opacity white)
- Value: "$1,234.56" - 16pt bold white
- Height: 130pt
- Padding: 16pt

**My Cards Card (Right)**
- Background: White
- Icon: creditcard - 20pt (teal)
- Title: "My Cards" - 14pt semibold (teal)
- Height: 130pt
- Padding: 16pt

#### Row 2
**Exchange Card (Left)**
- Background: White
- Icon: arrow.left.arrow.right - 20pt (teal)
- Title: "Exchange" - 14pt semibold (teal)
- Height: 130pt
- Padding: 16pt

**Cashback Card (Right)**
- Background: Orange (#FF671D)
- Icon: gift - 20pt (white)
- Title: "Cashback" - 13pt medium (70% opacity white)
- Value: "0.00 UZS" - 14pt bold white
- Height: 130pt
- Padding: 16pt

### 3. HorizontalCardsSection

#### Header
- Title: "Your Accounts" - 16pt bold (text primary)
- Padding: 12pt bottom

#### Cards Container (Scrollable)
- Horizontal scroll, no indicators
- Gap: 12pt between cards
- Padding: 20pt bottom

**Add Account Card**
- Width: Flexible (minWidth based on content)
- Height: 140pt
- Background: White
- Border: 1pt light gray
- Icon: "+" - 24pt semibold (teal)
- Text: "Add Account" - 12pt semibold (teal)
- Corner radius: 20pt

**TRON Wallet Card (if present)**
- Width: Flexible
- Height: 140pt
- Background: Beige 50% opacity
- Border: 1pt teal 30% opacity
- Content:
  - Label: "TRON Wallet" - 12pt bold (text primary)
  - Address: "T2Vq...8Qv9" - 10pt regular (text secondary)
  - Balance: "1,234.56 USDT" - 16pt bold (text primary)
- Corner radius: 20pt
- Padding: 12pt

### 4. KYCNotificationCard

#### Layout
- HStack with icon + text
- Background: Teal
- Corner radius: 12pt
- Padding: 16pt

#### Content
- Icon: exclamationmark.circle.fill - 20pt white
- Text: "Complete KYC to access all features" - 14pt medium white
- Button: GradientButton

## 🔄 States & Animations

### Loading States
```
Balance Loading:  BalanceSkeleton (animated opacity 0.3 → 0.7)
Pull Refresh:     RefreshControl (native iOS)
Card Loading:     Opacity animation (if needed)
```

### Animation Timings
```
Skeleton Opacity:  1.0 second (repeat forever)
   0→1:           0.3 → 0.7 (500ms)
   1→0:           0.7 → 0.3 (500ms)

Scroll Animation:  Smooth (native)
```

### Interaction States
```
Card Tap:         Opacity 0.7 (active)
Button Press:     Handled by GradientButton
Scroll:           Smooth deceleration
```

## 📱 Responsive Design

### All Devices
- Padding: 16pt horizontal (except header which uses 20pt)
- Cards: Grow/shrink with screen width
- Font sizes: Fixed (not scaled)
- Heights: Fixed

### iPad (Landscape)
- All layouts work
- Padding might be increased for better UX (future consideration)

### Small Phones (iPhone SE)
- All cards still visible and functional
- Horizontal cards are scrollable if needed
- Touch targets: All ≥ 44x44 pts

## 🎬 Interaction Flows

### Quick Action Card Taps
```
USDT Balance → Navigate to Crypto Tab
My Cards → Navigate to Cards Screen
Exchange → Navigate to Exchange Screen
Cashback → Navigate to Cashback Screen (future)
```

### Horizontal Card Taps
```
Add Account → Open account creation flow
TRON Wallet → Show wallet details / transactions
```

### Header Interactions
```
Search Icon → Open search
Logo → Might show app menu (future)
```

## 🔐 Accessibility Considerations

### Current Implementation
- ✅ All text readable
- ✅ Touch targets ≥ 44x44
- ✅ Color contrast meets WCAG AA
- ✅ Proper font sizes

### Recommended Improvements
- Add VoiceOver labels
- Add accessibility hints for cards
- Increase touch targets for small text
- Add accessibility container roles

## 🎨 Design System Reference

### Spacing Scale
```
4pt:   Extra small
8pt:   Small
12pt:  Medium
16pt:  Large
20pt:  Extra large
24pt:  XXL
```

### Corner Radii
```
12pt:  Small elements (cards, buttons)
16pt:  Medium elements
20pt:  Large elements (account cards)
24pt:  Extra large (quick action cards)
40pt:  Section bottom radius
```

### Shadow (Optional)
```
Light:    0 1px 3px rgba(0,0,0,0.1)
Medium:   0 4px 6px rgba(0,0,0,0.1)
Deep:     0 10px 15px rgba(0,0,0,0.1)
```

## 💾 Component Files

| File | Purpose | Status |
|------|---------|--------|
| BalanceSkeleton.swift | Skeleton loader | ✅ Complete |
| HomeView.swift | Main layout | ✅ Complete |
| ExchangeBalanceCardSection.swift | Exchange screen | ✅ Updated |

## 📚 Related Files

- `AppColors.swift` - Color definitions
- `Fonts.swift` - Font extensions
- `GradientButton.swift` - Button component
- `HomeViewModel.swift` - Data logic

---

This visual guide provides detailed specifications for implementing the redesigned HomeView.
Use this as a reference when updating the design or debugging layout issues.
