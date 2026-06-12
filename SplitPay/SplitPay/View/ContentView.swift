//
//  ContentView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI


struct ContentView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(\.presentationMode) private var presentationMode
    @State private var selectedTab: Int = 0
    var body: some View {
        @Bindable var navigationPath = navigationManager
        Group{
            if authManager.isAuthenticated {
                if authManager.isFromPasswordRecovery {
                    NavigationStack {
                        PasswordResetView(onCancel: {
                            Task {
                                await authManager.cancelPasswordReset()
                            }
                        })
                    }
                } else {
                    NavigationStack(path: $navigationPath.navigationPath) {
                        TabView(selection: $selectedTab){
                            
                            Tab("Home", systemImage: "house", value: 0){
                                HomeView()
                            }
                            Tab("Split", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90",  value: 1){
                                ManualReceiptView()
                            }
                            
                            Tab("Setting", systemImage: "gearshape",  value: 2){
                                ProfileView()
                            }
                        }
                        .tint(ConstantValues.primaryColor)
                        .onChange(of: selectedTab){
                            navigationManager.resetTabSwitch()
                            receiptManager.loadEmptyReceipt()
                        }
                        .navigationDestination(for: NavigationDestinations.self){ destination in
                            switch destination {
                            case .cameraView:
                                ScanView()
                                    .toolbar(.hidden, for: .tabBar)
                            case .verificationView:
                                ReceiptVerificationView()
                                    .toolbar(.hidden, for: .tabBar)
                            case .itemAssignmentView:
                                ItemAssignmentView()
                                    .toolbar(.hidden, for: .tabBar)
                            case .paymentView:
                                paymentView()
                                    .toolbar(.hidden, for: .tabBar)
                            case .receiptDetailView:
                                if let receiptID = navigationManager.selectedReceiptID{
                                    ReceiptDetailView(receiptID: receiptID)
                                        .toolbar(.hidden, for: .tabBar)
                                }
                            case .allReceiptsView:
                                AllReceiptsView()
                            case .resetPasswordView:
                                PasswordResetView()
                                    .toolbar(.hidden, for: .tabBar)
                                    .navigationBarBackButtonHidden(true)
                            }
                            
                        }
                        .alert("Receipt Scan Failed", isPresented: $navigationPath.showErrorMessage){
                            Button("OK", role: .cancel) {}
                        } message: {
                            Text(navigationManager.errorMessage ?? "Something went wrong with the AI. Please try again.")
                        }
                    }
                }

            } else {
                LoginView()
            }
        }
        .onChange(of: authManager.isAuthenticated) {
            if authManager.isAuthenticated {
                selectedTab = 0
            }
        }

    }
        
}


#Preview {
    ContentView()
}
