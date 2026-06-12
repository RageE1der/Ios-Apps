//
//  ReceiptDetailView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/20/26.
//
//

import SwiftUI

struct ReceiptDetailView: View {

    let receiptID: UUID

    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager

    @State private var detailData: (Receipts, [AssignedItem])? = nil
    @State private var isLoading = true
    @State private var loadError = false

    var body: some View {
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()

            if isLoading {
                ProgressView("Loading receipt...")
            } else if loadError {
                
               ErrorView()
                
            } else if let (receipt, assignedItems) = detailData {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {

                        HStack(alignment: .top) {
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(receipt.merchantName ?? "Unknown Store")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundStyle(ConstantValues.textBlackColor)

                                Text(receipt.formatDate)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(ConstantValues.textGrayColor)
                                
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text("$\(String(format: "%.2f", receipt.total ?? 0))")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundStyle(ConstantValues.primaryColor)

                                Text("TOTAL")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(0.8)
                                    .foregroundStyle(ConstantValues.textGrayColor)
                            }
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Text("ITEMS")
                                .font(.system(size: 13, weight: .bold))
                                .tracking(1)
                                .foregroundStyle(ConstantValues.primaryColor)

                            ForEach(receipt.receiptItems) { item in
                                let assigned = assignedItems.first(where: { $0.item.supabaseID == item.supabaseID })
                                DetailItemRowView(item: item, assignedItem: assigned)
                            }
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { navigationManager.navigationPath.removeLast() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                    }
                    .foregroundStyle(ConstantValues.primaryColor)
                }
            }
        }
        .task {
            if let data = await authManager.fetchFullReceiptData(ReceiptID: receiptID) {
                detailData = data
            } else {
                loadError = true
            }
            isLoading = false
        }
    }
}

