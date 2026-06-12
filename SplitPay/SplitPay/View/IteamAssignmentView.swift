//
//  IteamAssignment.swift
//  SplitPay
//
//  Created by Kush Patel on 4/13/26.
//

import SwiftUI

struct ItemAssignmentView: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(AuthManager.self) private var authManager
    
    @State private var selectedUserID: UUID? = nil
    @State private var showCommitError = false
    @State private var showUnassignedItemAlert = false
    
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    
                    TopView(
                        storeName: receiptManager.storeName,
                        date: receiptManager.receiptDate,
                        total: receiptManager.total
                    )
                    
                    MemberAvatarRow(
                        selectedUserID: $selectedUserID,
                        currentUserID: authManager.userProfile?.id
                    )
                    
                    SplitEvenlyCard(members: receiptManager.members)
                    
                    ReceiptItemsSection(
                        items: receiptManager.parsedReceipt?.receiptItems ?? [],
                        assignedItems: receiptManager.assignedItems,
                        members: receiptManager.members
                    )
                         
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
            }
            
            Button(action: {
                if !receiptManager.unassignedItems.isEmpty {
                    showUnassignedItemAlert = true
                        return
                    }
                Task {
                    
                    let changedAssignedItems = receiptManager.changedAssignedItems()
                    await authManager.commitUserSplits(receiptManager.assignedItems, changedAssignedItems: changedAssignedItems)
                    if authManager.commitError != nil {
                        showCommitError = true
                    }
                    else {
                        receiptManager.markSplitsAsCommitted()
                        navigationManager.goPaymentScreen()
                    }
                }
                
            }) {
                Circle()
                    .fill(ConstantValues.textBlackColor)
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: "checkmark")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(ConstantValues.whiteColor)
                    }
            }
            .disabled(authManager.isCommitting)
            .padding(.trailing, 20)
            .padding(.bottom, 25)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    if let receipt = receiptManager.parsedReceipt {
                        navigationManager.goVerificationScreen(receipt: receipt)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        
                    }
                }
            }
        }
        .overlay {
            if authManager.isCommitting {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .overlay {
                        ProgressView("Saving splits...")
                            .padding(24)
                            .background(ConstantValues.whiteColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 4)
                    }
            }
        }
        
        .alert("Save Failed", isPresented: $showCommitError) {
            Button("Try Again", role: .cancel) {
                authManager.commitError = nil
            }
        } message: {
            Text(authManager.commitError ?? "Something went wrong saving your assignments. Please try again.")
        }
        
        .alert("Unassigned Items", isPresented: $showUnassignedItemAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You have \(receiptManager.unassignedItems.count) item\(receiptManager.unassignedItems.count == 1 ? "" : "s") that haven't been assigned to anyone. Please assign all items before continuing.")
        }
    }
}

struct TopView: View {
    let storeName: String
    let date: String
    let total: Double
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(storeName)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(ConstantValues.textBlackColor)
                
                Text("\(date)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(String(format: "%.2f", total))")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(ConstantValues.primaryColor)
                
                Text("TOTAL BILL")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
        }
        
    }
       
}


struct SplitEvenlyCard: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    
    let members: [SplitMember]
    
    
    var body: some View {
        
        
        @Bindable var manager = receiptManager
        
        RectangleShapeView(heightValue: 65, fillValue: ConstantValues.whiteColor, horizonatalPadding: 0)
            .overlay{
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        TextView(value: "Split evenly")
                        
                        Text("Auto-divide remaining total among everyone")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $manager.evenlySplit)
                        .labelsHidden()
                        .tint(ConstantValues.primaryColor)
                        .onChange(of: receiptManager.evenlySplit) { _, isOn in
                            if isOn {
                                receiptManager.splitEvenly(members)
                            }
                        }
                }
                .padding(.horizontal, 20)
            }
    }
}



struct MemberAvatarRow: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    
    @Binding var selectedUserID: UUID?
    
    let currentUserID: UUID?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(receiptManager.members) { member in
                    let isSelected = selectedUserID == member.id
                    let isCurrentUser = member.user.id == currentUserID
                  
                    MemberIconView(
                        member: member,
                        isSelected: isSelected,
                        isCurrentUser: isCurrentUser,
                        currentUserID: currentUserID,
                        selectedUserID: $selectedUserID
                    )
                }
                
                AddMemberButton()
            }
            .padding(.top, 10)
            .padding(.horizontal, 10)
            
        }
        
    }
}

struct MemberIconView: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
 
    let member: SplitMember
    let isSelected: Bool
    let isCurrentUser: Bool
    let currentUserID: UUID?
    @Binding var selectedUserID: UUID?
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(ConstantValues.textGrayColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }
                    .overlay(
                        Circle()
                            .stroke(
                                isSelected ? ConstantValues.primaryColor : Color.clear,
                                lineWidth: 3
                            )
                            .frame(width: 68, height: 68)
                    )
 
                if isSelected && !isCurrentUser && !receiptManager.isCommitted {
                    Button(action: {
                        if let currentUserID {
                            receiptManager.removeMember(userID: member.user.id, currentUserID: currentUserID)
                            selectedUserID = nil
                        }
                    }) {
                        Circle()
                            .fill(ConstantValues.errorColor)
                            .frame(width: 20, height: 20)
                            .overlay {
                                Image(systemName: "xmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(ConstantValues.whiteColor)
                            }
                    }
                }
            }
 
            Text(member.user.display_name)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(
                    isSelected ? ConstantValues.primaryColor : ConstantValues.textBlackColor
                )
        }
        .onTapGesture {
            selectedUserID = isSelected ? nil : member.id
        }
    }
}
struct AddMemberButton: View {
    
    @State private var showAddMemberView = false
    var body: some View {
        Button(action: {showAddMemberView = true}) {
            VStack(spacing: 6) {
                Circle()
                    .strokeBorder(ConstantValues.textGrayColor.opacity(0.4), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }

                Text("Add")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
        }
        .sheet(isPresented: $showAddMemberView) {
                   AddMemberSearchSheet()
               }
    }
}



struct ReceiptItemsSection: View {
    let items: [ReceiptItems]
    let assignedItems: [AssignedItem]
    let members: [SplitMember]
    
    private var unassignedItems: [ReceiptItems] {
        items.filter { item in
            !assignedItems.contains(where: { $0.item.id == item.id })
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("RECEIPT ITEMS")
                .font(.system(size: 13, weight: .bold))
                .tracking(1)
                .foregroundStyle(ConstantValues.primaryColor)
            
            if !unassignedItems.isEmpty {
                TextSectionView(
                    title: "UNASSIGNED ITEMS",
                    countTitle: "\(unassignedItems.count) remaining",
                    countColor: ConstantValues.errorColor
                )
                ForEach(unassignedItems) { item in
                    UnassignedItemRowView(item: item, members: members)
                }
            }
            
            if !assignedItems.isEmpty {
                TextSectionView(
                    title: "Assigned ITEMS",
                    countTitle: "\(assignedItems.count) assigned",
                    countColor: ConstantValues.textGreenColor
                )
                ForEach(assignedItems) { item in
                    AssignedItemRowView(assignedItem: item, members: members)
                }
            }
        }
    }
}


struct TextSectionView: View {
    let title: String
    let countTitle: String
    let countColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(countColor)
                
                Text(countTitle)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(countColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(countColor.opacity(0.12))
                    .clipShape(Capsule())
            }
            
        }
    }
}

struct UnassignedItemRowView: View {
    let item: ReceiptItems
    
    let members: [SplitMember]

    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @State private var showUserPicker = false

    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ItemRowView(
                name: item.name,
                quantity: item.quantity,
                totalPrice: item.totalprice
            )
                
            Button(action: { showUserPicker = true }) {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .medium))
                    
                    Text("Add Person")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundStyle(ConstantValues.textBlackColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.clear)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(ConstantValues.textGrayColor.opacity(0.3), lineWidth: 1)
                )
            }

        }
        .padding(20)
        .background(ConstantValues.whiteColor)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(ConstantValues.errorColor.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        )
        .sheet(isPresented: $showUserPicker) {
            MemberPickerSheetView(
                members: members.map { $0.user },
                itemID: item.id,
                onSelect: { user in
                    receiptManager.addAssignee(itemID: item.id, user: user)
                }
            )
        }
    }
}

struct AssignedItemRowView: View {
    let assignedItem: AssignedItem
    let members: [SplitMember]

    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @State private var showUserPicker = false
    
    var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                ItemRowView(
                    name: assignedItem.item.name,
                    quantity: assignedItem.item.quantity,
                    totalPrice: assignedItem.item.totalprice
                )
               
                if let perPerson = assignedItem.perPerson, assignedItem.assignees.count > 1 {
                    Text("$\(String(format: "%.2f", perPerson)) each")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ConstantValues.textGreenColor)
                }
                AssigneUserImageView(
                    assignedItem: assignedItem,
                    members: members
                )

                if assignedItem.assignees.count > 1 {
                    Text("Splitting \(assignedItem.assignees.count) ways")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ConstantValues.primaryColor)
                }
            }
 
        .padding(20)
        .background(ConstantValues.whiteColor)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(ConstantValues.errorColor.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        )
        .sheet(isPresented: $showUserPicker) {
            MemberPickerSheetView(
                members: members.map { $0.user },
                itemID: assignedItem.item.id,
                onSelect: { user in
                    receiptManager.addAssignee(itemID: assignedItem.item.id, user: user)
                }
            )
        }
    }
}


struct ItemRowView: View {
    let name: String
    let quantity: Double?
    let totalPrice: Double?
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(ConstantValues.textBlackColor)

                if let quantity {
                    Text("Qty: \(String(format: "%.2f", quantity))")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(ConstantValues.textGrayColor)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("$\(String(format: "%.2f", totalPrice ?? 0))")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(ConstantValues.textBlackColor)

            }
        }
    }
}

struct AssigneUserImageView: View {
    let assignedItem: AssignedItem
    let members: [SplitMember]

    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @State private var showPicker = false
        
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false){
            HStack(spacing: 6) {
                
                ForEach(assignedItem.assignees) { user in
                    Button(action: { receiptManager.removeAssignee(itemID: assignedItem.item.id, userID: user.id) })
                    {
                        HStack(spacing: 4){
                            Text("\(user.display_name.uppercased())")
                                .font(.system(size: 14, weight: .semibold))
                            
                            
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .foregroundStyle(ConstantValues.whiteColor)
                        .background(ConstantValues.primaryColor)
                        .clipShape(Capsule())
                        
                    }
                }
                let assignedIDs = Set(assignedItem.assignees.map { $0.id })
                let remaining = members.filter { !assignedIDs.contains($0.user.id) }
                if !remaining.isEmpty {
                    Button(action: {showPicker = true}) {
                        HStack(spacing: 6) {
                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .medium))
                        }
                        .foregroundStyle(ConstantValues.textBlackColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.clear)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(ConstantValues.textGrayColor.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
        }
        .sheet(isPresented: $showPicker) {
            MemberPickerSheetView(
                members: members.map { $0.user },
                itemID: assignedItem.item.id,
                onSelect: { user in
                    receiptManager.addAssignee(itemID: assignedItem.item.id, user: user)
                }
            )
        }
    }
}


