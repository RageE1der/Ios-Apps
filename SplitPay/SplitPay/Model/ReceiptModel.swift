//
//  ReceiptModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import Foundation

struct ReceiptItems: Codable, Identifiable {
    var id = UUID()
    var supabaseID: UUID?
    var name: String
    var price: Double?
    var quantity: Double?
    var totalprice: Double?
    var discount: ReceiptDiscount?
    
    enum CodingKeys: String, CodingKey {
        case name
        case price
        case quantity
        case totalprice = "total_price"
        case discount
    }
}

struct ReceiptDiscount: Codable {
    let description: String
    let amount: Double
}

struct Receipts: Codable, Identifiable {
    var id = UUID()
    var supabaseID: UUID?
    var merchantName: String?
    var address: String?
    var date: String?
    var receiptItems: [ReceiptItems]
    var subTotal: Double?
    var tax: Double?
    var total: Double?
    let discounts: [ReceiptDiscount]
    
    enum CodingKeys: String, CodingKey {
        case merchantName = "merchant_name"
        case address
        case date
        case receiptItems = "receipt_items"
        case subTotal = "sub_total"
        case tax
        case total
        case discounts
    }
    
    var formatDate: String {
        guard let date else { return "" }
        let parts = date.prefix(10).split(separator: "-")
        guard parts.count == 3 else { return date }
        return "\(parts[1])/\(parts[2])/\(parts[0])"
    }
}

struct UserProfile: Decodable, Identifiable{
    let id: UUID
    let username: String
    let display_name: String
    let avatar_url: String?
}

struct APIResponse: Codable {
    let success: Bool
    let receipt: Receipts?
    let error: String?
    let message: String?
}

struct Transaction: Identifiable, Decodable {
    let id: UUID
    let merchantName: String
    let category: String?
    let totalAmount: Double?
    let date: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case merchantName = "merchant_name"
        case category
        case totalAmount = "total_amount"
        case date = "scanned_at"
    }
    
    var formatDate: String {
        guard let date else { return "" }
        let parts = date.prefix(10).split(separator: "-")
        guard parts.count == 3 else { return date }
        return "\(parts[1])/\(parts[2])/\(parts[0])"
    }
}

enum NavigationDestinations: Hashable {
    case cameraView
    case verificationView
    case itemAssignmentView
    case paymentView
    case receiptDetailView
    case allReceiptsView
    case resetPasswordView
}

struct SplitMember: Identifiable {
    let id = UUID()
    let user: UserProfile
    var amount: Double
}


struct AssignedItem: Identifiable {
    let id = UUID()
    var item: ReceiptItems
    var assignees: [UserProfile]
    var perPerson: Double? {
        assignees.isEmpty ? nil : (item.totalprice ?? 0) / Double(assignees.count)
    }
}

struct ReceiptInsertData: Decodable{
    let id: UUID
}

struct ReceiptItemInsertData: Decodable {
    let id: UUID
}

struct ItemAssignmentInsert: Encodable {
    let receiptID: UUID
    let receiptItemClientID: UUID
    let userID: UUID
 
    enum CodingKeys: String, CodingKey {
        case receiptID = "receipt_id"
        case receiptItemClientID = "receipt_item_client_id"
        case userID = "user_id"
    }
}

struct MonthlyStats: Codable {
    let scansCount: Int
    let totalAmount: Double
    let avgAmount: Double
    
    enum CodingKeys: String, CodingKey {
        case scansCount = "scans_count"
        case totalAmount = "total_amount"
        case avgAmount = "avg_amount"
    }
    
}


struct ReceiptItemsData: Decodable{
    let id: UUID
    let name: String
    let price: Double?
    let receiptID: UUID?
    
    enum CodingKeys: String, CodingKey {
            case id
            case name
            case price
            case receiptID = "receipt_id"
        }
}

struct SplitItemUserData: Decodable {
    let itemID: UUID
    let userID: UUID
    let users: UserInfo

    enum CodingKeys: String, CodingKey {
        case itemID = "item_id"
        case userID = "user_id"
        case users
    }
}

struct UserInfo: Decodable {
    let displayName: String
    let userName: String

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
        case userName = "username"
    }
}

struct AllTimeStats: Codable {
    let receiptsCount: Int
    let totalScanned: Double
    let splitWithCount: Int
    
    enum CodingKeys: String, CodingKey {
        case receiptsCount = "receipts_count"
        case totalScanned = "total_scanned"
        case splitWithCount = "split_with_count"
    }
}


struct DraftReceipt: Identifiable, Decodable {
    let id: UUID
    let merchantName: String
    let totalAmount: Double?
    let date: String?

    enum CodingKeys: String, CodingKey {
        case id
        case merchantName = "merchant_name"
        case totalAmount  = "total_amount"
        case date         = "scanned_at"
    }

    var formatDate: String {
        guard let date, !date.isEmpty else { return "" }
        let parts = date.prefix(10).split(separator: "-")
        guard parts.count == 3 else { return "" }
        return "\(parts[1])/\(parts[2])/\(parts[0])"
    }
}

