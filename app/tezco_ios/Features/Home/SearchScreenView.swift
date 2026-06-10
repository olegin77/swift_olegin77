//
//  SearchScreenView.swift
//  tezco_ios
//

import SwiftUI

struct SearchScreenView: View {
    @State private var searchText = ""

    var body: some View {
        ZStack {
            AppColors.appBackground.ignoresSafeArea()

            if searchText.isEmpty {
                Text("search.placeholder".localized)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
            } else {
                // Replace with real results when search logic is added
                List {
                    Text("\("search.resultsFor".localized) \(searchText)")
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("search".localized)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "search.prompt".localized)
    }
}
