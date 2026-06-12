//
//  RecentScansSection.swift
//  SplitPay
//
//  Created by Kush Patel on 4/9/26.
//

import SwiftUI

struct RecentScanView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        VStack(spacing: 12) {
            if authManager.recentReceiptsFetchError {
                
                ErrorView()
                
            } else if authManager.recentReceipts.isEmpty{
                Text("No recent scans")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ConstantValues.subheaderColor)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 20)
            } else {
                ForEach(authManager.recentReceipts) { receipts in
                    RectangleShapeView(heightValue: 85, fillValue: ConstantValues.whiteColor, horizonatalPadding: 0)
                        .overlay{
                            Button(action: {
                                navigationManager.goReceiptDetailScreen(id: receipts.id)
                            }) {
                                ReceiptRowView(receipt: receipts)
                            }
                        }
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    HomeView()
}
