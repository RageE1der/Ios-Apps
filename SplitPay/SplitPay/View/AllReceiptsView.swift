//
//  AllReceiptsView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/21/26.
//

import SwiftUI

struct AllReceiptsView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager
    
    @State private var allReceipts: [Transaction] = []
    @State private var isLoading = true
    @State private var loadError = false
    @State private var searchText = ""
    
    var searchReceipts: [Transaction] {
        if searchText.isEmpty {
            return authManager.getAllReceipts
        }
        return authManager.getAllReceipts.filter {
            $0.merchantName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            
            if authManager.allReceiptsLoading {
                ProgressView("Loading receipts...")
            } else if authManager.allReceiptsError {
               ErrorView()
            } else if searchReceipts.isEmpty {
                Text(searchText.isEmpty ? "No receipts found" : "No results for \"\(searchText)\"")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ConstantValues.subheaderColor)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(searchReceipts) { receipts in
                            RectangleShapeView(heightValue: 85, fillValue: ConstantValues.whiteColor, horizonatalPadding: 0)
                                .overlay {
                                    Button(action: {
                                        navigationManager.goReceiptDetailScreen(id: receipts.id)
                                    }) {
                                        ReceiptRowView(receipt: receipts)
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            }
        }
        .navigationTitle("All Receipts")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search by store Name")
        .task { await authManager.getAllReceipts() }
    }
    
   
}


