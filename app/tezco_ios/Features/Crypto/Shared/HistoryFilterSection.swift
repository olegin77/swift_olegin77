import SwiftUI

struct HistoryFilterSection: View {
    @Binding var selectedFilter: CryptoHistoryFilter
    let filters: [CryptoHistoryFilter]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(filters, id: \.self) { filter in
                FilterButton(
                    title: filter.localized,
                    isSelected: selectedFilter == filter,
                    action: { selectedFilter = filter }
                )
            }
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.urbanist(size: 12, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : AppColors.primaryButton)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? AppColors.primaryButton : Color.clear)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(AppColors.primaryButton, lineWidth: 1)
                )
        }
    }
}

