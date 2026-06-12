//
//  DraftReceiptsView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/23/26.
//

import SwiftUI

struct DraftReceiptsView: View {

    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager

    @State private var isLoadingDraft = false
    @State private var draftLoadingError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 6) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ConstantValues.primaryColor)
                Text("UNFINISHED SPLITS")
                    .font(.system(size: 13, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(ConstantValues.primaryColor)
            }
            .padding(.horizontal, 20)
            if draftLoadingError {
                ErrorView()
                    .padding(.horizontal, 20)
            } else{
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(authManager.draftReceipts) { draft in
                            DraftReceiptCardView(
                                draft: draft,
                                isLoading: isLoadingDraft
                            ) {
                                Task {
                                    isLoadingDraft = true
                                    let sucess = await receiptManager.LoadDraftReceipt(draft, authManager: authManager)
                                    if sucess {
                                        navigationManager.goItemAssignmentScreen(receipt: receiptManager.parsedReceipt!)
                                    } else {
                                        draftLoadingError = true
                                    }
                                    isLoadingDraft = false
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

struct DraftReceiptCardView: View {
    
        let draft: DraftReceipt
        let isLoading: Bool
        let onContinue: () -> Void
        
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(draft.merchantName)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(ConstantValues.textBlackColor)
                            .lineLimit(1)
                        
                        Text(draft.formatDate)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }
                
                    Spacer()
                    
                    Text("DRAFT")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.6)
                        .foregroundStyle(ConstantValues.primaryColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(ConstantValues.primaryColor.opacity(0.12))
                        .clipShape(Capsule())
                }
            
            Text("$\(String(format: "%.2f", draft.totalAmount ?? 0.0))")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(ConstantValues.textBlackColor)
        
            
            Button(action: onContinue) {
                HStack(spacing: 6) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: ConstantValues.whiteColor))
                            .scaleEffect(0.8)
                    } else {
                        Text("Continue splitting")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(ConstantValues.whiteColor)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(ConstantValues.whiteColor)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(isLoading ? ConstantValues.textGrayColor : ConstantValues.primaryColor)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .disabled(isLoading)
        }
        .padding(16)
        .frame(width: 220)
        .background(ConstantValues.whiteColor)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(ConstantValues.primaryColor.opacity(0.25), lineWidth: 1.5)
        )
    }
}

