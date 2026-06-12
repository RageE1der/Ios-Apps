//
//  NavigationManager.swift
//  SplitPay
//
//  Created by Kush Patel on 4/10/26.
//


import Foundation

@Observable
class NavigationManager {
    var navigationPath: [NavigationDestinations] = []
    var parsedReceipt: Receipts?
    var errorMessage: String?
    var showErrorMessage = false
    var selectedReceiptID: UUID? = nil
   
    
    func goHomeError(_ errormessage: String){
        errorMessage = errormessage
        showErrorMessage = true
        navigationPath.removeAll()
    }
    
    func goHome() {
        navigationPath.removeAll()
    }
    
    func goVerificationScreen(receipt: Receipts){
        parsedReceipt = receipt
        navigationPath.removeAll()
        navigationPath.append(.verificationView)
    }
    
    
    func goItemAssignmentScreen(receipt: Receipts){
        parsedReceipt = receipt
        navigationPath.append(.itemAssignmentView)
    }
    
    
    func goPaymentScreen(){
        navigationPath.append(.paymentView)
    }
    
    func goReceiptDetailScreen(id: UUID) {
        selectedReceiptID = id
        navigationPath.append(.receiptDetailView)
    }
    

    func resetTabSwitch() {
        navigationPath.removeAll()
        parsedReceipt = nil
        selectedReceiptID = nil
    }
    
    
    func goAllReceiptsScreen() {
        navigationPath.append(.allReceiptsView)
    }
    
    func goResetPasswordView(){
        navigationPath.removeAll()
        navigationPath.append(.resetPasswordView)
    }
}
