//
//  SetttingView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI

struct ProfileView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(NavigationManager.self) private var navigationManager
    
    @State private var showPasswordResetSheet = false
    
    private var displayName: String {
        authManager.userProfile?.display_name ?? ""
    }
    
    private var username: String {
        authManager.userProfile?.username ?? ""
    }
    
    private var initials: String {
        let parts = displayName.split(separator: " ")
        if parts.count >= 2 {
            return ((parts[0].first.map(String.init) ?? "") + (parts[1].first.map(String.init) ?? "")).uppercased()
        }
        return String(displayName.prefix(2)).uppercased()
    }
    
    var body: some View {
        
        
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    
                    HStack(spacing: 10) {
                        Circle()
                            .fill(ConstantValues.primaryColor)
                            .frame(width: 30, height: 30)
                            .overlay {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(ConstantValues.whiteColor)
                            }
                        
                        Text("Profile")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(ConstantValues.textBlackColor)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    
                    ProfileHeaderView(
                        initials: initials,
                        displayName: displayName,
                        username: username
                    )
                    .padding(.top, 8)
                    
                    RectangleShapeView(heightValue: 120, fillValue: ConstantValues.whiteColor)
                        .overlay {
                            StatRowView(
                                statValueOne: "\(authManager.allTimeStats?.receiptsCount ?? 0)",
                                statValueTwo: "$\(String(format: "%.2f", authManager.allTimeStats?.totalScanned ?? 0.0))",
                                statValueThree: "\(authManager.allTimeStats?.splitWithCount ?? 0)",
                                scansLabel: "Receipts",
                                totalLabel: "Scanned",
                                avgLabel: "Split With",
                                headerTitle: "Your Activity",
                                headerSubtitle: "All time",
                                headerIcon: nil
                            )
                        }
                    RectangleShapeView(heightValue: 150, fillValue: ConstantValues.whiteColor)
                        .overlay{
                            VStack(spacing: 0) {
                                
                                SettingsMenuRowView(
                                    iconName: "doc.text",
                                    iconBackgroundColor: ConstantValues.textPurpleColor.opacity(0.15),
                                    iconTintColor: ConstantValues.textPurpleColor,
                                    title: "Receipt History",
                                    action: { navigationManager.goAllReceiptsScreen()}
                                )
                               
                                Divider()
                                    .padding(.horizontal, 40)
                                
                                SettingsMenuRowView(
                                    iconName: "person",
                                    iconBackgroundColor: ConstantValues.primaryColor.opacity(0.15),
                                    iconTintColor: ConstantValues.primaryColor,
                                    title: "Reset Password",
                                    action: { showPasswordResetSheet = true }
                                )
                                
                                
//                                Divider()
//                                    .padding(.horizontal, 40)
//                                
//                                SettingsMenuRowView(
//                                    iconName: "person.2",
//                                    iconBackgroundColor: ConstantValues.textOrangeColor.opacity(0.20),
//                                    iconTintColor: ConstantValues.textOrangeColor,
//                                    title: "Friends List",
//                                    action: {print ("Friends List")}
//                                )
                            }
                        }
                    
                    
                    Button(action: {
                        Task { await authManager.signOut() }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Log Out")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundStyle(ConstantValues.errorColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(ConstantValues.errorColor.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 24)
                }
            }
        }
        .task {
            await authManager.getAllTimeStats()
        }
        .sheet(isPresented: $showPasswordResetSheet) {
            PasswordResetView()
        }

        
    }
}



struct ProfileHeaderView: View {
    let initials: String
    let displayName: String
    let username: String
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(ConstantValues.primaryColor.opacity(0.40), lineWidth: 4)
                Circle()
                    .fill(ConstantValues.primaryColor)
                    .padding(4)
                Text(initials)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(ConstantValues.whiteColor)
            }
            .frame(width: 120, height: 120)
            
            Text(displayName)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(ConstantValues.textBlackColor)
            
            Text("@\(username)")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ConstantValues.primaryColor)
        }
    }
}


struct SettingsMenuRowView: View {
    let iconName: String
    let iconBackgroundColor: Color
    let iconTintColor: Color
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(iconBackgroundColor)
                    .frame(width: 34, height: 34)
                    .overlay {
                        Image(systemName: iconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(iconTintColor)
                    }
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ConstantValues.textBlackColor)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 16)
        }
    }
}
