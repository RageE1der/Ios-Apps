//
//  ReceiptVerificationModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/10/26.
//

import Foundation

@Observable
class ReceiptVerificationManager {
    
    var parsedReceipt: Receipts?
    var editingItemID: UUID?
    var addItems = false
    var editingStoreName = false
    var evenlySplit = false
    
    var deleteItemsList: [UUID] = []
    
    private(set) var committedSplits: [UUID: Set<UUID>] = [:]
    
    var isCommitted: Bool {
        !committedSplits.isEmpty
    }
    
    var storeName: String {
        parsedReceipt?.merchantName ?? "Unknown Store"
    }
    
    var receiptDate: String {
        parsedReceipt?.date ?? ""
    }
    
    var itemCount: Int {
        parsedReceipt?.receiptItems.count ?? 0
    }
    
    var itemIDs: [UUID] {
        parsedReceipt?.receiptItems.map { $0.id } ?? []
    }
    
    var subTotal: Double {
        parsedReceipt?.subTotal ?? 0
    }
    
    var tax: Double {
        parsedReceipt?.tax ?? 0
    }
    
    var total: Double {
        parsedReceipt?.total ?? 0
    }
    var storeAddress: String {
        parsedReceipt?.address ?? ""
    }
    
    
    func loadReceipt(_ receipt: Receipts){
        self.members = []
        self.assignedItems = []
        self.deleteItemsList = []
        self.committedSplits = [:]
        self.evenlySplit = false
        self.editingItemID = nil
        self.addItems = false
        self.editingStoreName = false
        self.parsedReceipt = receipt
    }
    

    func startEditing(itemID: UUID){
        editingItemID = itemID
    }
    
    func cancleEditing() {
        editingItemID = nil
    }
    
    var members: [SplitMember] = []
    var assignedItems: [AssignedItem] = []
    
    var unassignedItems: [ReceiptItems] {
        let assignedIDs = Set(assignedItems.map { $0.item.id })
        return parsedReceipt?.receiptItems.filter { !assignedIDs.contains($0.id) } ?? []
    }

    
    var assignedCount: Int {
        assignedItems.count
    }
    
    func deleteItem(itemID: UUID){
        guard var receipt = parsedReceipt else { return }
        if let item = receipt.receiptItems.first(where: { $0.id == itemID }),
           let serverID = item.supabaseID {
            print("Adding to deleteItemsList: \(serverID)")
            deleteItemsList.append(serverID)
        }
        assignedItems.removeAll { $0.item.id == itemID }
        receipt.receiptItems.removeAll { $0.id == itemID }
        receipt = recalculateTotal(receipt)
        parsedReceipt = receipt
        editingItemID = nil
       
    }
    
    func saveItem(id: UUID, name: String, price: Double, quantity: Double, discountPrice: Double) {
        guard var receipt = parsedReceipt else { return }
        guard let index = receipt.receiptItems.firstIndex(where: { $0.id == id }) else { return }
          
        receipt.receiptItems[index].name = name
        receipt.receiptItems[index].price = price
        receipt.receiptItems[index].quantity = quantity
        receipt.receiptItems[index].totalprice = (price * quantity) - discountPrice

        if discountPrice > 0 {
            receipt.receiptItems[index].discount = ReceiptDiscount(description: "Discount", amount: discountPrice)
        } else {
            receipt.receiptItems[index].discount = nil
        }
        
        receipt = recalculateTotal(receipt)
        parsedReceipt = receipt
        editingItemID = nil
        
    }
    
    func startAddingItem() {
        addItems = true
    }

    func cancelAddingItem() {
       addItems = false
    }
    
    func startEditingStoreName() {
        editingStoreName = true
    }
    func cancelEditingStoreName() {
        editingStoreName = false
    }
    func getItem(id: UUID) -> ReceiptItems? {
        parsedReceipt?.receiptItems.first { $0.id == id }
    }
    
    func finalizedReceipt() -> Receipts? {
       return parsedReceipt
    }
    
    
    func addItem(name: String, price: Double, quantity: Double, discountPrice: Double) {
        
        guard var receipt = parsedReceipt else { return }
        var discount: ReceiptDiscount? = nil
        if discountPrice > 0 {
            discount = ReceiptDiscount(description: "Discount", amount: discountPrice)
        }
        let newItem = ReceiptItems(
            name: name,
            price: price,
            quantity: quantity,
            totalprice: (price * quantity) - discountPrice,
            discount: discount
        )
        receipt.receiptItems.append(newItem)
        parsedReceipt?.receiptItems.append(newItem)
        receipt = recalculateTotal(receipt)
        parsedReceipt = receipt
        addItems = false
       
    }
   
    func saveStoreName(name: String) {
        guard var receipt = parsedReceipt else { return }
        receipt.merchantName = name
        parsedReceipt = receipt
        editingStoreName = false
    }
    
    func recalculateTotal(_ receipt: Receipts) -> Receipts{
        var recalcauteReceipt = receipt
        var subtotal = 0.0
       
        for item in recalcauteReceipt.receiptItems {
            subtotal += item.totalprice ?? 0
        }
        recalcauteReceipt.subTotal = subtotal
        recalcauteReceipt.total = subtotal + (recalcauteReceipt.tax ?? 0)
        return recalcauteReceipt
    }
    
   

    func assignItem(_ item: ReceiptItems, to users: [UserProfile]) {
        let assigned = AssignedItem(item: item, assignees: users)
        assignedItems.append(assigned)
    }

    func unassignItem(id: UUID) {
        assignedItems.removeAll { $0.id == id }
    }
    
    func addAssignee(itemID: UUID, user: UserProfile){
        if let index = assignedItems.firstIndex(where: { $0.item.id == itemID }) {
            guard !assignedItems[index].assignees.contains(where: { $0.id == user.id }) else { return }
            assignedItems[index].assignees.append(user)
        } else {
            guard let item = parsedReceipt?.receiptItems.first(where: { $0.id == itemID }) else { return }
            let assigned = AssignedItem(item: item, assignees: [user])
            assignedItems.append(assigned)
        }
        
        if evenlySplit {
            guard let index = assignedItems.firstIndex(where: { $0.item.id == itemID }) else { return }
            let assignedIDs = Set(assignedItems[index].assignees.map { $0.id })
            let remaining = members.filter { !assignedIDs.contains($0.user.id) }
            for member in remaining {
                assignedItems[index].assignees.append(member.user)
            }
        }
        updateMemberSplitAmount()
    }
    
    func removeAssignee(itemID: UUID, userID: UUID) {
        guard let index = assignedItems.firstIndex(where: { $0.item.id == itemID }) else { return }
        
        assignedItems[index].assignees.removeAll { $0.id == userID }

        if assignedItems[index].assignees.isEmpty {
            assignedItems.remove(at: index)
        }
        
        if evenlySplit {
            evenlySplit = false
        }
        
        updateMemberSplitAmount()
    }
    
    func splitEvenly(_ members: [SplitMember]){
        guard !members.isEmpty else { return }
        let users = members.map { $0.user }
        let allItems = parsedReceipt?.receiptItems ?? []
        assignedItems.removeAll()
       for item in allItems {
           if !assignedItems.contains(where: { $0.item.id == item.id }) {
               assignItem(item, to: users)
           }
       }
    
        updateMemberSplitAmount()
    }
    
    func updateSupabaseID (_ updatedItems: [ReceiptItems]){
        guard var receipt = parsedReceipt else { return }
        
        for updatedItem in updatedItems {
            if let index = receipt.receiptItems.firstIndex(where: {$0.id == updatedItem.id}) {
                receipt.receiptItems[index].supabaseID = updatedItem.supabaseID
            }
            
            for i in assignedItems.indices {
                if assignedItems[i].item.id == updatedItem.id {
                    assignedItems[i].item.supabaseID = updatedItem.supabaseID
                }
            }
        }
        
        parsedReceipt = receipt
    }
    
    func updateSupabaseReceiptID(_ id: UUID) {
        parsedReceipt?.supabaseID = id
    }
    
    func updateMemberSplitAmount() {
        var total: [UUID: Double] = [:]
        
        for assignedItem in assignedItems {
            guard !assignedItem.assignees.isEmpty else { continue }
            
            let perPerson = (assignedItem.item.totalprice ?? 0) / Double(assignedItem.assignees.count)
            
            for users in assignedItem.assignees {
                if var currentTotal = total[users.id] {
                    currentTotal += perPerson
                    total[users.id] = currentTotal
                } else {
                    total[users.id] = perPerson
                }
            }
            
            for i in members.indices {
                members[i].amount = total[members[i].user.id] ?? 0
            }

        }
    }
    
    
    func removeMember(userID: UUID, currentUserID: UUID) {
        guard userID != currentUserID else { return }
        guard !isCommitted else { return }
        members.removeAll { $0.user.id == userID }
        for i in assignedItems.indices {
            assignedItems[i].assignees.removeAll { $0.id == userID }
        }
        assignedItems.removeAll { $0.assignees.isEmpty }
        if evenlySplit {
            evenlySplit = false
        }
        updateMemberSplitAmount()
    }
    
    func markSplitsAsCommitted() {
        for assignedItem in assignedItems {
            guard let itemID = assignedItem.item.supabaseID else { continue }
            committedSplits[itemID] = Set(assignedItem.assignees.map { $0.id })
        }
    }
 
    func changedAssignedItems() -> [AssignedItem] {
        return assignedItems.filter { assignedItem in
            guard let itemID = assignedItem.item.supabaseID else { return true }
            let currentAssignees = Set(assignedItem.assignees.map { $0.id })
            return committedSplits[itemID] != currentAssignees
        }
    }
    
    func loadEmptyReceipt(){
        loadReceipt(Receipts(
            receiptItems: [],
            discounts: []
        ))
    }
    
    func setTax(_ tax: Double) {
        guard var receipt = parsedReceipt else { return }
        receipt.tax = tax
        receipt = recalculateTotal(receipt)
        parsedReceipt = receipt
    }
    
    func LoadDraftReceipt(_ draftReceit: DraftReceipt, authManager: AuthManager) async -> Bool {
        guard let (receipt, assignedItems) = await authManager.fetchFullReceiptData(ReceiptID: draftReceit.id)
        else { return  false }
        loadReceipt(receipt)
        
        for assigned in assignedItems {
            self.assignedItems.append(assigned)
        }
        updateMemberSplitAmount()
        markSplitsAsCommitted()
        
        if let userProfile = authManager.userProfile,
           !members.contains(where: { $0.user.id == userProfile.id }) {
            members.insert(SplitMember(user: userProfile, amount: 0), at: 0)
        }
        return true
    }
    
}

