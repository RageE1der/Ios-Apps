//
//  AuthViewModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/4/26.
//

import SwiftUI
import Supabase
import Foundation


@Observable
class AuthManager {
   
    private(set) var session: Session? = nil
    private(set) var accessToken: String?
    private(set) var isAuthenticated = false
    private(set) var accessEmail: String?
    private(set) var userProfile: UserProfile?
    var isLoading = false
    var recentReceiptsFetchError = false
    
    var errorMessage: String?
    
    var isCommitting = false
    var commitError: String?
    
    var recentReceipts: [Transaction] = []
    var monthlyStats: MonthlyStats?
    var allTimeStats: AllTimeStats?
    
    var getAllReceipts: [Transaction] = []
    var allReceiptsError = false
    var allReceiptsLoading = false
    
    var draftReceipts: [DraftReceipt] = []
    var daftReceiptLoading = false
    
    var isLoadingApp: Bool = true
    var launchProgress: Double = 0.0
    var launchStatus: String = "Starting up..."
    
    
    let regexPattern : [(label: String, pattern: String)] = [
        ("At least 8 characters",  ".{8,}"),
        ("Uppercase letter (A–Z)", ".*[A-Z].*"),
        ("Lowercase letter (a–z)", ".*[a-z].*"),
        ("Number (0–9)",           ".*[0-9].*"),
        ("Symbol (!@#$...)",       ".*[!@#$%^&*()_+\\-=\\[\\]{}|;':\",./<>?].*"),
    ]
    
    let passwordRequirmentLabels : [String] = [
        "At least 8 characters",
        "Uppercase letter (A–Z)",
        "Lowercase letter (a–z)",
        "Number (0–9)",
        "Symbol (!@#$...)"
    ]
    
    var isUpdatingPassword: Bool = false
    var passwordResetError: String? = nil
    var isFromPasswordRecovery: Bool = false

    
    private var realtimeChannel: RealtimeChannelV2?
    private let userEmailKey = "splitpay_user_email"
    
    init() {
        ListenAuthChanges()
    }
    
    func singup(email: String, password: String, name: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await client.auth.signUp(
                email: email,
                password: password,
                data: ["display_name": AnyJSON.string(name)]
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
        
    }
    
    func singin(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            
            try await client.auth.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
            
        }
        isLoading = false
        
    }
    
    func signOut() async {
        errorMessage = nil
        do {
            try await client.auth.signOut()
            resetAuthState()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    
    func setUser(email: String, session: Session?){
        self.session = session
        self.accessEmail = email
        self.isAuthenticated = true
        saveUserEmail(email)
        
    }
    
    func resetAuthState() {
        self.session = nil
        self.accessEmail = nil
        self.isAuthenticated = false
        self.userProfile = nil
        self.recentReceipts = []
        self.monthlyStats = nil
        self.isFromPasswordRecovery = false
        isLoadingApp = false
        deleteUserEmail()
    }
    
    
    private func ListenAuthChanges() {
        Task {
            for await (event, session) in client.auth.authStateChanges {
                switch event {
                case .initialSession, .signedIn:
                    if let session, !session.isExpired {
                        
                        self.session = session
                        self.accessEmail = session.user.email
                        self.isAuthenticated = true
                        if !isFromPasswordRecovery{
                            
                            launchStatus = "Loading profile..."
                            launchProgress = 0.2
                            await getUserProfile()
                            
                            launchStatus = "Fetching receipts..."
                            launchProgress = 0.5
                            await getRecentReceipts()
                            
                            launchStatus = "Loading stats..."
                            launchProgress = 0.75
                            await getMonthlyStats()
                            
                            launchStatus = "Connecting real-time..."
                            launchProgress = 0.9
                            await RealtimeItemSpliting()
                            
                            launchStatus = "Done!"
                            launchProgress = 1.0
                        }
                        
                        isLoadingApp = false
                    } else {
                        resetAuthState()
                        isLoadingApp = false
                    }
                case .tokenRefreshed:
                    if let session {
                        self.session = session
                        self.accessToken = session.accessToken
                        self.accessEmail = session.user.email
                        self.isAuthenticated = true
                        
                        launchStatus = "Loading profile..."
                        launchProgress = 0.2
                        await getUserProfile()
                        
                        launchStatus = "Fetching receipts..."
                        launchProgress = 0.5
                        await getRecentReceipts()
                        
                        launchStatus = "Loading stats..."
                        launchProgress = 0.75
                        await getMonthlyStats()
                        
                        launchStatus = "Connecting real-time..."
                        launchProgress = 0.9
                        await RealtimeItemSpliting()
                        
                        launchStatus = "Done!"
                        launchProgress = 1.0
                    }
                    isLoadingApp = false
                case .userUpdated:
                    if let session {
                        self.session = session
                        self.accessEmail = session.user.email
                        await getUserProfile()
                    }
                case .passwordRecovery:
                    isFromPasswordRecovery = true
                case .signedOut:
                    await stopRealTime()
                    try await client.auth.signOut()
                    resetAuthState()
                default:
                    break
                }
            }
        }
    }
    
    
    func getUserProfile() async{
        guard let userID = session?.user.id else {return}
        do{
            let userProfileData: UserProfile = try await client
                .from("users")
                .select("id, username, display_name, avatar_url")
                .eq("id", value: userID)
                .single()
                .execute()
                .value
            self.userProfile = userProfileData
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: userEmailKey)
    }
    func deleteToken() {
        UserDefaults.standard.removeObject(forKey: userEmailKey)
    }
    func saveUserEmail(_ email: String) {
        
        UserDefaults.standard.set(email, forKey: userEmailKey)
    }
    func deleteUserEmail() {
        
        UserDefaults.standard.removeObject(forKey: userEmailKey)
    }
    
    func loadSupabaseSession() {
        Task {
            if let session = try? await client.auth.session {
                self.session =  session
                self.accessEmail = session.user.email
                self.isAuthenticated = true
            }
        }
    }
    
    
    func commitReceipt(_ receipt: Receipts, userID: UUID) async -> (UUID, [ReceiptItems])? {
        isCommitting = true
        commitError = nil
        
        do {
            let receiptdata: ReceiptInsertData = try await client
                .from("receipts")
                .insert([
                    "merchant_name": AnyJSON.string(receipt.merchantName ?? ""),
                    "total_amount": AnyJSON.double(receipt.total ?? 0),
                    "created_by": AnyJSON.string(userID.uuidString),
                    "is_standalone": AnyJSON.bool(true)
                ])
                .select("id")
                .single()
                .execute()
                .value
            
            let serverReceiptID = receiptdata.id
            
            var updatedItems: [ReceiptItems] = []
            for item in receipt.receiptItems {
                let insertedItem: ReceiptItemInsertData = try await client
                    .from("receipt_items")
                    .insert([
                        "receipt_id": AnyJSON.string(serverReceiptID.uuidString),
                        "name": AnyJSON.string(item.name),
                        "price": AnyJSON.double(item.totalprice ?? item.price ?? 0)
                    ])
                    .select("id")
                    .single()
                    .execute()
                    .value
                
                var updatedItem = item
                updatedItem.supabaseID = insertedItem.id
                updatedItems.append(updatedItem)
            }
            
            isCommitting = false
            
            await getRecentReceipts()
            await getMonthlyStats()
            
            return (serverReceiptID, updatedItems)
            
            
        } catch {
            commitError = error.localizedDescription
            print("Commit error: \(error)")
            isCommitting = false
            return nil
        }
    }
    
    func commitUserSplits(_ assignedItems: [AssignedItem], changedAssignedItems: [AssignedItem]) async {
        isCommitting = true
        commitError = nil
 
        do {
            
            let ChangedItemIDs = changedAssignedItems.compactMap{ $0.item.supabaseID?.uuidString }
            for itemsID in ChangedItemIDs{
                try await client
                    .from("item_splits")
                    .delete()
                    .eq("item_id", value: itemsID)
                    .execute()
            }
            
            let splitItems: [[String: AnyJSON]] = changedAssignedItems.flatMap { assignedItem in
                guard let itemID = assignedItem.item.supabaseID else { return [[String: AnyJSON]]() }
                let amountOwed = (assignedItem.item.totalprice ?? 0) / Double(assignedItem.assignees.count)
                return assignedItem.assignees.map { user in
                    [
                        "item_id": AnyJSON.string(itemID.uuidString),
                        "user_id": AnyJSON.string(user.id.uuidString),
                        "amount_owed": AnyJSON.double(amountOwed)
                    ]
                }
            }
 
            guard !splitItems.isEmpty else {
                isCommitting = false
                return
            }
 
            try await client
                .from("item_splits")
                .insert(splitItems)
                .execute()
 
        } catch {
            commitError = error.localizedDescription
        }
 
        isCommitting = false
    }
    
    func getRecentReceipts() async {
        
        guard session != nil else {return}
        self.recentReceiptsFetchError = false
        do {
            let receiptsData = try await client
                .from("receipts")
                .select("id, merchant_name, total_amount, scanned_at")
                .order("scanned_at", ascending: false)
                .limit(5)
                .execute()
            
            let receipts = try JSONDecoder().decode([Transaction].self, from: receiptsData.data)
            self.recentReceipts = receipts
            
        } catch {
            print("Failed to fetch recent receipts: \(error)")
            self.recentReceiptsFetchError = true
        }
        
    }
    
    
    func RealtimeItemSpliting () async {
        guard let userID = session?.user.id else {return}
        guard realtimeChannel == nil else { return }
        
        let channel  = client.channel("item_splits:\(userID.uuidString)")
        
        let changeStream = channel.postgresChange(
          AnyAction.self,
          schema: "public",
          table: "item_splits",
          filter: .eq("user_id", value: userID.uuidString)
        )
        
        do {
            try await channel.subscribeWithError()
        }
        catch{
            print("Realtime subscription error: \(error)")
            return
        }
        
        self.realtimeChannel = channel
        
        Task {
            for await _ in changeStream {
                await getRecentReceipts()
                await getMonthlyStats()
            }
        }
    }
    
    func stopRealTime() async {
        if let channel = realtimeChannel {
            await channel.unsubscribe()
            self.realtimeChannel = nil
        }
    }
    
    
    func getMonthlyStats() async {
        guard session != nil else { return }
        
        do {
            let stats: MonthlyStats = try await client
                .rpc("get_monthly_stats")
                .single()
                .execute()
                .value
            
            self.monthlyStats = stats
        } catch {
            print("Failed to fetch monthly stats: \(error)")
        }
    }
    
    
    func searchUsers(query: String) async -> [UserProfile]? {
        
        let searchquery = "%\(query)%"
        
        do {
            let results: [UserProfile] = try await client
                .from("user_directory")
                .select()
                .or("display_name.ilike.\(searchquery),username.ilike.\(searchquery)")
                .limit(10)
                .execute()
                .value
            return results
        } catch is CancellationError {
            return nil
        } catch {
            print("searchUsers failed: \(error)")
            return []
        }
    }
    
    func updateReceipt(_ receipt: Receipts, userID: UUID) async -> [ReceiptItems]? {
        isCommitting = true
        commitError = nil
        
        guard let supabaseReceiptID = receipt.supabaseID else {
            commitError = "Receipt has no server ID."
            isCommitting = false
            return nil
        }
        
        print("Updating receipt total to: \(receipt.total ?? 0)")
        
        do {
            try await client
                .from("receipts")
                .update([
                    "merchant_name": AnyJSON.string(receipt.merchantName ?? ""),
                    "total_amount": AnyJSON.double(receipt.total ?? 0)
                ])
                .eq("id", value: supabaseReceiptID.uuidString)
                .execute()
            
            var updatedItems: [ReceiptItems] = []
            
            for item in receipt.receiptItems {
                if let existingServerID = item.supabaseID {
                    
                    try await client
                        .from("receipt_items")
                        .update([
                            "name": AnyJSON.string(item.name),
                            "price": AnyJSON.double(item.totalprice ?? item.price ?? 0)
                        ])
                        .eq("id", value: existingServerID.uuidString)
                        .execute()
                    
                    updatedItems.append(item)
                    
                } else {
                   
                    let insertedItem: ReceiptItemInsertData = try await client
                        .from("receipt_items")
                        .insert([
                            "receipt_id": AnyJSON.string(supabaseReceiptID.uuidString),
                            "name": AnyJSON.string(item.name),
                            "price": AnyJSON.double(item.totalprice ?? item.price ?? 0)
                        ])
                        .select("id")
                        .single()
                        .execute()
                        .value
                    
                    var updatedItem = item
                    updatedItem.supabaseID = insertedItem.id
                    updatedItems.append(updatedItem)
                }
            }
            
            isCommitting = false
            return updatedItems
            
        } catch {
            commitError = error.localizedDescription
            print("updateReceipt error: \(error)")
            isCommitting = false
            return nil
        }
    }

    func deletePendingItems(_ deleteItems: [UUID]) async {
        print("Deleting items: \(deleteItems)")
        guard !deleteItems.isEmpty else { return }
        
        do {
            for id in deleteItems {
                try await client
                    .from("item_splits")
                    .delete()
                    .eq("item_id", value: id.uuidString)
                    .execute()
            }
            
            
            for id in deleteItems {
                try await client
                    .from("receipt_items")
                    .delete()
                    .eq("id", value: id.uuidString)
                    .execute()
            }
        } catch {
            print("Error Deleting Items: \(error)")
        }
    }
    
    func fetchFullReceiptData(ReceiptID: UUID) async -> (Receipts, [AssignedItem])? {
        guard session != nil else { return nil }
        do {
            let receipts = try await client
                .from("receipts")
                .select("id, merchant_name, total_amount, scanned_at")
                .eq("id", value: ReceiptID.uuidString)
                .single()
                .execute()
            
            let receiptsData = try JSONDecoder().decode(Transaction.self, from: receipts.data)
           
            
            let receiptItemsData = try await client
                .from("receipt_items")
                .select("id, name, price")
                .eq("receipt_id", value: ReceiptID.uuidString)
                .execute()
 
            let receiptItemsJson = try JSONDecoder().decode([ReceiptItemsData].self, from: receiptItemsData.data)
            
            let receiptItems: [ReceiptItems] = receiptItemsJson.map { row in
                var item = ReceiptItems(name: row.name, price: row.price, quantity: nil, totalprice: row.price)
                item.supabaseID = row.id
                return item
            }
            
            let itemSplitData = try await client
                .from("item_splits")
                .select("item_id, user_id, users(display_name, username)")
                .in("item_id", values: receiptItemsJson.map { $0.id.uuidString })
                .execute()
            
            let splitRows = try JSONDecoder().decode([SplitItemUserData].self, from: itemSplitData.data)
            let assignedItems: [AssignedItem] = receiptItems.compactMap { item -> AssignedItem? in
                guard let serverID = item.supabaseID else { return nil }
                let usersAssigned = splitRows
                    .filter { $0.itemID == serverID }
                    .map { UserProfile(id: $0.userID, username: $0.users.userName, display_name: $0.users.displayName, avatar_url: nil) }
                if usersAssigned.isEmpty { return nil }
                return AssignedItem(item: item, assignees: usersAssigned)
            }
            
            var receipt = Receipts(
                receiptItems: receiptItems,
                discounts: []
            )
            receipt.supabaseID = receiptsData.id
            receipt.merchantName = receiptsData.merchantName
            receipt.date = receiptsData.date
            receipt.total = receiptsData.totalAmount
            
            return (receipt, assignedItems)
        
        } catch {
            print("Failed to fetch full receipt data: \(error)")
            return nil
        }
    }
    
    
    func getAllReceipts() async {
        guard session != nil else { return }
        allReceiptsLoading = true
        allReceiptsError = false
        do {
            let receiptsData = try await client
                .from("receipts")
                .select("id, merchant_name, total_amount, scanned_at")
                .order("scanned_at", ascending: false)
                .execute()
            getAllReceipts =  try JSONDecoder().decode([Transaction].self, from: receiptsData.data)
        } catch {
            print("Failed to fetch all receipts: \(error)")
            allReceiptsError = true
        }
        allReceiptsLoading = false
    }
    
    func getAllTimeStats() async {
        guard session != nil else { return }
        
        do {
            let stats: AllTimeStats = try await client
                .rpc("get_all_time_stats")
                .single()
                .execute()
                .value
            
            self.allTimeStats = stats
        } catch {
            print("Failed to fetch all stats: \(error)")
        }
    }
    
    func ValidatePassword(_ password: String) -> Bool {
        regexPattern.allSatisfy {
            (try? NSRegularExpression(pattern: $0.pattern))
                .map{ $0.firstMatch(in: password, range: NSRange(password.startIndex..., in: password)) != nil } ?? false
        }
    }
    
    func sendPasswordResetEmail(email: String) async {
        
    
        do {
            try await client.auth.resetPasswordForEmail(
                email,
                redirectTo: URL(string: "splitpay://reset-password")
            )
        } catch {
            passwordResetError = error.localizedDescription
        }
    }
    
    
    func PasswordResetDeepLink(url: URL) async {
        guard url.scheme == "splitpay", url.host == "reset-password" else { return }
        do {
            isFromPasswordRecovery = true
            try await client.auth.session(from: url)
            isLoadingApp = false
        } catch {
            isFromPasswordRecovery = false
            isLoadingApp = false
            passwordResetError = error.localizedDescription
        }
    }
        
    func updatePassword(_ newPassword: String) async {
        isUpdatingPassword = true
        do {
            try await client.auth.update(user: UserAttributes(password: newPassword))
            passwordResetError = nil
            isUpdatingPassword = false
            if isFromPasswordRecovery {
                isFromPasswordRecovery = false
                await signOut()
            }
        } catch {
            passwordResetError = error.localizedDescription
            isUpdatingPassword = false
        }
    }
    
    func cancelPasswordReset() async {
        isFromPasswordRecovery = false
        await signOut()
    }
    
    func fetchDraftReceipt() async {
        guard let userID = session?.user.id else { return }
        daftReceiptLoading = true
        
        do {
            let allDraftItems: [DraftReceipt] = try await client
                .rpc("get_draft_receipts", params: ["user_id": userID.uuidString])
                .execute()
                .value

            draftReceipts = allDraftItems
            daftReceiptLoading = false
            
        }catch {
            print("fetchDraftReceipts error: \(error)")
            draftReceipts = []
            daftReceiptLoading = false
        }
    }
}

