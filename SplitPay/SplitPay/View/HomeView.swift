//
//  HomeView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

//TODO: implement topbarview buttons actions

import SwiftUI

struct HomeView:View {
    
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(AuthManager.self) private var authManager
        
    private var firstName: String {
        authManager.userProfile?.display_name ?? ""
    }
    
    private var currentMonthYear: String {
        let dateFormat = DateFormatter()
        dateFormat.dateFormat = "MMMM yyyy"
        return dateFormat.string(from: Date())
    }
    
    
    var body: some View {
        ZStack(alignment: .bottomTrailing){
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            ScrollView{
                VStack{
                    TopBarView()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("Hey, \(firstName)")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(ConstantValues.textBlackColor)
                            Text("👋")
                                .font(.system(size: 26))
                        }
                        
                        Text("You've scanned \(authManager.monthlyStats?.scansCount ?? 0) receipt\(authManager.monthlyStats?.scansCount == 1 ? "" : "s") this month")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundStyle(ConstantValues.textGrayColor.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 15)
                    
                    RectangleShapeView(heightValue: 130, fillValue: ConstantValues.whiteColor)
                        .overlay {
                            
                            StatRowView(
                                statValueOne: "\(authManager.monthlyStats?.scansCount ?? 0)",
                                statValueTwo: "$\(String(format: "%.2f", authManager.monthlyStats?.totalAmount ?? 0.0))",
                                statValueThree: "$\(String(format: "%.2f", authManager.monthlyStats?.avgAmount ?? 0.0))",
                                scansLabel: "Scans",
                                totalLabel: "Total",
                                avgLabel: "Avg",
                                headerTitle: "This Month",
                                headerSubtitle: currentMonthYear,
                                headerIcon: "calendar"
                            )
                        }
                        .padding(.bottom, 15)
                    
                    if authManager.daftReceiptLoading || !authManager.draftReceipts.isEmpty {
                        DraftReceiptsView()
                            .padding(.vertical, 20)
                    }

                    HStack{
                        Text("Recent Scans")
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        
                    }
                    .padding(.horizontal, 20)
                    
                    RecentScanView()
                }
            }
            ScanReceiptButton{
                navigationManager.navigationPath.append(.cameraView)
            }
                .padding(.trailing, 20)
                .padding(.bottom, 25)
        }
        .task {
            await authManager.fetchDraftReceipt()
        }
    }
}


struct TopBarView: View {
    var body: some View {
        ZStack {
            Text("SplitSnap")
                .font(.system(size: 18, weight: .bold))
                .frame(maxWidth: .infinity)
            
            HStack {
                Spacer()
                IconButton(systemName: "bell")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

struct IconButton: View {
    
    let systemName: String

    var body: some View {
        Button(action: {}) {
            Image(systemName: systemName)
                .font(.system(size: 25, weight: .regular))
                .foregroundColor(ConstantValues.textBlackColor)
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color(.gray), lineWidth: 1)
                )
        }
    }
}


struct ScanReceiptButton: View {
    var ScanReceiptButtonAction: () -> Void
    
    var body: some View {
        Button {
            ScanReceiptButtonAction()
        } label: {
            Capsule()
                .frame(width: 200, height: 50)
                .glassEffect()
                .foregroundStyle(ConstantValues.primaryColor.opacity(0.85))
                .overlay{
                    HStack(spacing: 9) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(ConstantValues.whiteColor)
                            
                        Text("SCAN RECEIPT")
                            .font(.system(size: 16, weight: .bold))
                            .tracking(0.8)
                            .foregroundColor(ConstantValues.whiteColor)
                    }
                }
                .glassEffect()
        }
    }
}
