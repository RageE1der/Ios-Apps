//
//  ReceiptVerificationView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/10/26.
//

import SwiftUI

struct ReceiptVerificationView: View {
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(AuthManager.self) private var authManager
    
    @State private var storeName = ""
    @State private var showCommitError = false
    
    var body: some View {
        if receiptManager.parsedReceipt != nil {
    
            ZStack(alignment: .bottom) {
            
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    
                    CapsuleShapeTextView(text: "VERIFYING", height: 125)
                        .padding(.top, 20)

                    if receiptManager.editingStoreName {
                        HStack(spacing: 10) {
                            TextField("Store name", text: $storeName)
                                .font(.system(size: 28, weight: .bold))
                                .textFieldStyle(.plain)
                                .padding()
                                .background(ConstantValues.whiteColor)
                                .cornerRadius(15)
                            Button(action: {
                                receiptManager.saveStoreName(name: storeName)
                            }) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 25, weight: .medium))
                                    .foregroundStyle(ConstantValues.textGreenColor)
                            }

                            Button(action: {
                                storeName = receiptManager.parsedReceipt?.merchantName ?? "Unknown Store"
                                receiptManager.cancelEditingStoreName()
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 25, weight: .medium))
                                    .foregroundStyle(ConstantValues.errorColor)
                            }
                        }
                    } else {
                        HStack {
                            Text(receiptManager.storeName)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(ConstantValues.textBlackColor)

                            Button(action: {
                                storeName = receiptManager.storeName
                                receiptManager.startEditingStoreName()
                            }) {
                                Image(systemName: "pencil")
                                    .font(.system(size: 25, weight: .medium))
                                    .foregroundStyle(ConstantValues.primaryColor)
                            }
                        }
                    }
                    Text("\(receiptManager.itemCount) items detected • $\(String(format: "%.2f", receiptManager.total))")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.gray)


                    VStack(alignment: .leading, spacing: 0) {

                       
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("STORE LOCATION")
                                    .font(.system(size: 18, weight: .bold))
                                    .tracking(0.8)
                                    .foregroundStyle(ConstantValues.primaryColor)
                                Text("\(storeName), \(receiptManager.storeAddress)")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(ConstantValues.textBlackColor)
                            }
                            
                            Spacer()
                            
                            Text(receiptManager.receiptDate)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.gray)
                            
                        }
                        .padding(20)

                        Divider()
                            .padding(.horizontal, 20)

                        VStack(spacing: 14) {
                            ForEach(receiptManager.itemIDs, id: \.self) { itemID in
                                if let item = receiptManager.getItem(id: itemID){
                                    if receiptManager.editingItemID == itemID {
                                        EditView(item: item)
                                    }
                                    else {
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
                            TotalView(title: "Subtotal",
                                      price: receiptManager.subTotal
                            )

                            TotalView(
                                title: "Tax",
                                price: receiptManager.tax)
                            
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

                    
                    Text("Missing something?")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .padding(.top, 8)

                    Button(action: { receiptManager.startAddingItem() }) {
                        CapsuleShapeView(titleText: "Add Manually", iconName: "pencil")
                    }
                    .padding(.bottom, 20)
                    Button(action: {
                        guard !authManager.isCommitting else {return}
                        guard let receipt = receiptManager.finalizedReceipt() else { return }
                        guard let userProfile = authManager.userProfile else { return }
                        
                        
                        let currentUserAdded  = receiptManager.members.contains { $0.user.id == userProfile.id }
                        
                            if !currentUserAdded {
                                receiptManager.members.insert(
                                    SplitMember(
                                        user: userProfile,
                                        amount: 0,
//                                        percentage: 0
                                    ), at: 0
                                )
                                
                            }
                        Task{
                            if receipt.supabaseID != nil {
                                
                                await authManager.deletePendingItems(receiptManager.deleteItemsList)
                                receiptManager.deleteItemsList = []
                                
                                
                                if let updatedItems = await authManager.updateReceipt(receipt, userID: userProfile.id){
                                    receiptManager.updateSupabaseID(updatedItems)
                                    
                                    if let latestReceipts = receiptManager.finalizedReceipt(){
                                        navigationManager.goItemAssignmentScreen(receipt: latestReceipts)
                                    }
                                } else {
                                    showCommitError = true
                                }
                            }else {
                                if let (supabaseReceiptID, updatedItems) = await authManager.commitReceipt(receipt, userID: userProfile.id) {
                                    receiptManager.updateSupabaseReceiptID(supabaseReceiptID)
                                    receiptManager.updateSupabaseID(updatedItems)
                                    navigationManager.goItemAssignmentScreen(receipt: receipt)
                                } else {
                                    showCommitError = true
                                }
                            }
                        }
                    }) {
                            CapsuleShapeView(titleText: "Confirm & Continue", iconName: "arrow.right")
                        }
                        .disabled(authManager.isCommitting)
                    }
                
                    
                }
                .padding(.horizontal, 20)
            
            }
            .overlay{
                if authManager.isCommitting {
                    ProgressView("Saving receipt...")
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                }
            }
            .onAppear {
                storeName = receiptManager.storeName
            }
            .onChange(of: receiptManager.parsedReceipt?.id) {
                storeName = receiptManager.storeName
            }
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { navigationManager.goHome() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Home")
                        }
                    }
                }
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
}


struct ReceiptItemRowView: View {
   
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    let item: ReceiptItems

    var body: some View {
        HStack {
            Circle()
                .fill(ConstantValues.primaryColor.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "basket")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(ConstantValues.primaryColor)
                }

            VStack(alignment: .leading, spacing: 5) {
                Text(item.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ConstantValues.textBlackColor)

                if let quantity = item.quantity, quantity > 1 {
                    Text("\(String(format: "%.2f", quantity)) @ $\(String(format: "%.2f", item.price ?? 0)) each")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.gray)
                }

                if let discount = item.discount {
                    Text("-$\(String(format: "%.2f", discount.amount)) \(discount.description)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ConstantValues.textGreenColor)
                }
            }

            Spacer()

            Text("$\(String(format: "%.2f", item.totalprice ?? 0))")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(ConstantValues.textBlackColor)

            Button(action: { receiptManager.startEditing(itemID: item.id) }) {
                Image(systemName: "pencil")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(ConstantValues.primaryColor)
                    .frame(width: 32, height: 32)
            }
        }
        .padding(12)
        .background(ConstantValues.pageBackgroundColor.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct TotalView: View {
    
    let title: String
    let price: Double?
    var titleFont: CGFloat? = nil
    var priceFont: CGFloat? = nil
    var textColor: Color? = nil
    var priceColor: Color? = nil
    
    var body: some View{
        HStack {
            Text(title)
                .font(.system(size: titleFont ?? 15, weight: .medium))
                .foregroundStyle(textColor ?? .gray)
            Spacer()
            Text("$\(String(format: "%.2f", price ?? 0))")
                .font(.system(size: priceFont ?? 15, weight: .semibold))
                .foregroundStyle(priceColor ?? ConstantValues.textBlackColor)
        }
    }
}

struct EditView: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    let item: ReceiptItems?
    
    @State private var nameText = ""
    @State private var priceText = ""
    @State private var quantityText = ""
    @State private var discountText = ""
    
    private var isEditing: Bool {
        item != nil
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Button(
                    action: {
                        guard let item else { return }
                        receiptManager.deleteItem(itemID: item.id)
                    })
                {
                    Image(systemName: "trash.circle")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(ConstantValues.errorColor)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                LabeledTextFieldView(
                    title: "Name",
                    placeholder: "Item name",
                    text: $nameText
                )
            }
            
            HStack(spacing: 12) {
                LabeledTextFieldView(
                    title: "Price",
                    placeholder: "0.00",
                    text: $priceText,
                    keyboard: .decimalPad
                )
                
                LabeledTextFieldView(
                    title: "Quantity",
                    placeholder: "1",
                    text: $quantityText,
                    keyboard: .decimalPad
                )
                
                LabeledTextFieldView(
                    title: "Discount",
                    placeholder: "0.00",
                    text: $discountText,
                    keyboard: .decimalPad
                )
            }
            
            HStack(spacing: 16) {
                Button(action: {
                    if isEditing{
                        receiptManager.cancleEditing() }
                    else {
                        receiptManager.cancelAddingItem()
                    }
                    
                }) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(ConstantValues.pageBackgroundColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .overlay {
                            Text("Cancel")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(ConstantValues.textGrayColor)
                        }
                }
                Button(action: {
                    if let item {
                        receiptManager.saveItem(
                            id: item.id,
                            name: nameText,
                            price: Double(priceText) ?? 0,
                            quantity: Double(quantityText) ?? 1,
                            discountPrice: Double(discountText) ?? 0
                        )
                    } else {
                        receiptManager.addItem(
                            name: nameText,
                            price: Double(priceText) ?? 0,
                            quantity: Double(quantityText) ?? 1,
                            discountPrice: Double(discountText) ?? 0
                        )
                    }
                }) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(nameText.isEmpty || priceText.isEmpty ? ConstantValues.textGrayColor : ConstantValues.primaryColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .overlay {
                            Text(isEditing ? "Save" : "Add")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(ConstantValues.whiteColor)
                        }
                }
                .disabled(nameText.isEmpty || priceText.isEmpty)
            }
            
        }
        .onAppear {
            nameText = item?.name ?? ""
            priceText = String(format: "%.2f", item?.price ?? 0)
            quantityText = String(format: "%.2f", item?.quantity ?? 1)
            discountText = String(format: "%.2f", item?.discount?.amount ?? 0)
        }
    }
}






struct LabeledTextFieldView: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TextView(value: title)
            RoundedRectangle(cornerRadius: 10)
                .fill(ConstantValues.whiteColor)
                .stroke(ConstantValues.textGrayColor.opacity(0.3), lineWidth: 1)
                .frame(height: 40)
                .overlay {
                    TextField(placeholder, text: $text)
                        .font(.system(size: 15, weight: .medium))
                        .keyboardType(keyboard)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 10)
                }
        }
    }
}


//#Preview {
//    NavigationStack {
//        ReceiptVerificationView()
//            .environment(NavigationManager())
//            .environment(
//                {
//                    let nav = ReceiptVerificationManager()
//                    nav.parsedReceipt = Receipts.sampleData
//                    return nav
//                }()
//            )
//    }
//}

