//
//  MaualReceiptView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/21/26.
//

import SwiftUI

struct ManualReceiptView: View {
   
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(AuthManager.self) private var authManager

    @State private var storeName = ""
    @State private var taxText = ""
    @State private var showCommitError = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {

                    CapsuleShapeTextView(text: "NEW RECEIPT", height: 175)
                        .padding(.top, 20)

                    TextField("Store name", text: $storeName)
                        .font(.system(size: 28, weight: .bold))
                        .textFieldStyle(.plain)
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .onChange(of: storeName) {
                            receiptManager.saveStoreName(name: storeName)
                        }

                    Text("\(receiptManager.itemCount) items • $\(String(format: "%.2f", receiptManager.total))")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.gray)

                    VStack(alignment: .leading, spacing: 0) {

                        VStack(spacing: 14) {
                            ForEach(receiptManager.itemIDs, id: \.self) { itemID in
                                if let item = receiptManager.getItem(id: itemID) {
                                    if receiptManager.editingItemID == itemID {
                                        EditView(item: item)
                                    } else {
                                        ReceiptItemRowView(item: item)
                                    }
                                }
                            }
                            if receiptManager.addItems {
                                EditView(item: nil)
                            }
                        }
                        .padding(20)

                        Divider()
                            .padding(.horizontal, 20)

                        VStack(spacing: 8) {
                            TotalView(title: "Subtotal", price: receiptManager.subTotal)

                            HStack {
                                Text("Tax")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(.gray)
                                Spacer()
                                HStack(spacing: 2) {
                                    Text("$")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(ConstantValues.textBlackColor)
                                    TextField("0.00", text: $taxText)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(ConstantValues.textBlackColor)
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.plain)
                                        .multilineTextAlignment(.trailing)
                                        .frame(width: 70)
                                        .onChange(of: taxText) {
                                            let filtered = taxText.filter { $0.isNumber || $0 == "." }
                                            let dotCount = filtered.filter { $0 == "." }.count
                                            taxText = dotCount > 1 ? String(filtered.dropLast()) : filtered
                                            receiptManager.setTax(Double(taxText) ?? 0)
                                        }
                                }
                            }

                            TotalView(
                                title: "Total",
                                price: receiptManager.total,
                                titleFont: 18,
                                priceFont: 22,
                                textColor: ConstantValues.textBlackColor,
                                priceColor: ConstantValues.textGreenColor
                            )
                            .padding(.top, 4)
                        }
                        .padding(20)
                    }
                    .background(ConstantValues.whiteColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    Text("Add your items")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .padding(.top, 8)

                    Button(action: { receiptManager.startAddingItem() }) {
                        CapsuleShapeView(titleText: "Add Item", iconName: "plus")
                    }

                    Button(action: {
                        guard !authManager.isCommitting else { return }
                        guard receiptManager.itemCount > 0 else { return }
                        guard !storeName.isEmpty else { return }
                        guard let receipt = receiptManager.finalizedReceipt() else { return }
                        guard let userProfile = authManager.userProfile else { return }

                        let currentUserAdded = receiptManager.members.contains { $0.user.id == userProfile.id }
                        if !currentUserAdded {
                            receiptManager.members.insert(
                                SplitMember(user: userProfile, amount: 0),
                                at: 0
                            )
                        }

                        Task {
                            if let (supabaseReceiptID, updatedItems) = await authManager.commitReceipt(receipt, userID: userProfile.id) {
                                receiptManager.updateSupabaseReceiptID(supabaseReceiptID)
                                receiptManager.updateSupabaseID(updatedItems)
                                if let latestReceipt = receiptManager.finalizedReceipt() {
                                    navigationManager.goItemAssignmentScreen(receipt: latestReceipt)
                                }
                            } else {
                                showCommitError = true
                            }
                        }
                    }) {
                        CapsuleShapeView(titleText: "Confirm & Continue", iconName: "arrow.right")
                    }
                    .disabled(authManager.isCommitting || receiptManager.itemCount == 0 || storeName.isEmpty)
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)
            }
        }
        .overlay {
            if authManager.isCommitting {
                ProgressView("Saving receipt...")
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
            }
        }
        .onAppear {
            receiptManager.loadEmptyReceipt()
            storeName = ""
            taxText = ""
        }
        .alert("Save Failed", isPresented: $showCommitError) {
            Button("Try Again", role: .cancel) {
                authManager.commitError = nil
            }
        } message: {
            Text(authManager.commitError ?? "Something went wrong saving your receipt. Please try again.")
        }
    }
}


struct CapsuleShapeTextView: View {
    let text: String
    let height: CGFloat
    var body: some View {
        Capsule()
            .foregroundStyle(ConstantValues.primaryColor)
            .frame(width: height , height: 25, alignment: .leading)
            .overlay {
                Text(text)
                    .font(.system(size: 15, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(ConstantValues.whiteColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
            }
    }
}
#Preview {
    ManualReceiptView()
        .environment(AuthManager())
        .environment(NavigationManager())
        .environment(ReceiptVerificationManager())
}

