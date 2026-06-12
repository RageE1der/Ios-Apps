//
//  BillView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI

struct paymentView: View {

    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(NavigationManager.self) private var navigationManager
    
    
    var body: some View {
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                   
                    Text("Request Payment")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .padding(.top, 16)
                        .padding(.bottom, 20)
                    
                    Text("\(receiptManager.storeName)")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(ConstantValues.textGrayColor)
                        .padding(.bottom, 20)
                    
                    RectangleShapeView(heightValue: 170, fillValue: ConstantValues.whiteColor, horizonatalPadding: 20)
                        .overlay {
                            VStack(spacing: 8) {
                                Text("TOTAL OWED TO YOU")
                                    .font(.system(size: 13, weight: .semibold))
                                    .tracking(1.2)
                                    .foregroundStyle(.secondary)
                                
                                Text("$\(String(format: "%.2f", receiptManager.total))")
                                    .font(.system(size: 44, weight: .bold))
                                    .foregroundStyle(ConstantValues.textBlackColor)
                                    
                                
                                Capsule()
                                    .fill(ConstantValues.primaryColor.opacity(0.15))
                                    .frame(width: 175, height: 28)
                                    .overlay {
                                        Text("\(receiptManager.members.count) \(receiptManager.members.count == 1 ? "person" : "people") to request")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(ConstantValues.primaryColor)
                                            .padding(.horizontal, 12)
                                    }
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.bottom, 24)
                    

                    Text("WHO OWES YOU")
                        .font(.system(size: 13, weight: .semibold))
                        .tracking(1.2)
                        .foregroundStyle(ConstantValues.textGrayColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 10)
                    
                    VStack(spacing: 10) {
                        ForEach(receiptManager.members) { member in
                            SplitMemberRow(member: member, amount: member.amount)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    
                    
                    Button {
                        navigationManager.goHome()
                    } label: {
                        RectangleShapeView(heightValue: 50, fillValue: ConstantValues.textBlackColor)
                            .overlay {
                                Text("Done")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(ConstantValues.whiteColor)
                            }
                    }
                    .padding(.vertical, 20)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    if !navigationManager.navigationPath.isEmpty {
                        navigationManager.navigationPath.removeLast()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                    }
                }
            }
        }
    }
}


struct SplitMemberRow: View {
    let member: SplitMember
    let amount: Double
 
    private var displayName: String { member.user.display_name }
    private var username: String { member.user.username }
 
    private var initials: String {
        let parts = displayName.split(separator: " ")
        if parts.count >= 2 {
            return ((parts[0].first.map(String.init) ?? "") + (parts[1].first.map(String.init) ?? "")).uppercased()
        }
        return String(displayName.prefix(2)).uppercased()
    }
 
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(ConstantValues.whiteColor)
            .frame(minHeight: 72)
            .overlay {
                HStack(spacing: 12) {
                    Circle()
                        .fill(ConstantValues.primaryColor.opacity(0.15))
                        .frame(width: 46, height: 46)
                        .overlay {
                            Text(initials)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(ConstantValues.primaryColor)
                        }
 
                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ConstantValues.textBlackColor)
                        Text("@\(username)")
                            .font(.system(size: 13))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }
 
                    Spacer()
 
                    Text("$\(String(format: "%.2f", amount))")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .padding(.trailing, 4)
 
                    Button {
                        sendIMessage(to: username, amount: amount, name: displayName)
                    } label: {
                        Circle()
                            .fill(ConstantValues.textGreenColor.opacity(0.15))
                            .frame(width: 38, height: 38)
                            .overlay {
                                Image(systemName: "message.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ConstantValues.textGreenColor)
                            }
                    }
 
                    Button {
                        openVenmo(username: username, amount: amount, note: "SplitPay")
                    } label: {
                        Circle()
                            .fill(Color(red: 0, green: 140/255, blue: 1).opacity(0.15))
                            .frame(width: 38, height: 38)
                            .overlay {
                                Text("V")
                                    .font(.system(size: 18, weight: .heavy, design: .serif))
                                    .italic()
                                    .foregroundStyle(Color(red: 0, green: 140/255, blue: 1))
                            }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
    }
 
    private func sendIMessage(to username: String, amount: Double, name: String) {
        let body = "Hey \(name), you owe $\(String(format: "%.2f", amount)) from our recent split on SplitPay!"
        let encoded = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "sms:&body=\(encoded)") {
            UIApplication.shared.open(url)
        }
    }
 
    private func openVenmo(username: String, amount: Double, note: String) {
        let encodedNote = note.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let formattedAmount = String(format: "%.2f", amount)
        if let url = URL(string: "venmo://paycharge?txn=charge&amount=\(formattedAmount)&note=\(encodedNote)") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    let receiptManager = ReceiptVerificationManager()
    let navigationManager = NavigationManager()

    receiptManager.loadReceipt(Receipts(
        merchantName: "Chipotle",
        address: nil,
        date: "2026-04-20",
        receiptItems: [
            ReceiptItems(name: "Burrito Bowl", price: 12.50, quantity: 1, totalprice: 12.50),
            ReceiptItems(name: "Chips & Guac", price: 4.25, quantity: 1, totalprice: 4.25),
            ReceiptItems(name: "Lemonade", price: 3.00, quantity: 2, totalprice: 6.00)
        ],
        subTotal: 22.75,
        tax: 1.95,
        total: 24.70,
        discounts: []
    ))

    receiptManager.members = [
        SplitMember(user: UserProfile(id: UUID(), username: "mayac", display_name: "Maya Chen", avatar_url: nil), amount: 12.50),
        SplitMember(user: UserProfile(id: UUID(), username: "jordanl", display_name: "Jordan Lee", avatar_url: nil), amount: 6.10),
        SplitMember(user: UserProfile(id: UUID(), username: "samp", display_name: "Sam Park", avatar_url: nil), amount: 6.10)
    ]

    return paymentView()
        .environment(receiptManager)
        .environment(navigationManager)
}
