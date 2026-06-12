//
//  AddMemberView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/18/26.
//

import SwiftUI

struct AddMemberSearchSheet: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var addMemberManager = AddMemberManager()
    
    private var existingMemberIDs: [UUID] {
        receiptManager.members.map { $0.user.id }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if addMemberManager.query.isEmpty {
                    AddMemberEmptyStateView(
                        icon: "magnifyingglass",
                        title: "Search for someone",
                        subtitle: "Find users by name or username"
                    )
                } else if addMemberManager.isSearching {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if addMemberManager.usersResults.isEmpty {
                    AddMemberEmptyStateView(
                        icon: "person.slash",
                        title: "No users found",
                        subtitle: "Try a different name or username"
                    )
                } else {
                    ResultsListView(results: addMemberManager.usersResults)
                }
            }
            .background(ConstantValues.pageBackgroundColor)
            .navigationTitle("Add Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(ConstantValues.primaryColor)
                }
            }
            .searchable(
                text: $addMemberManager.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search by name or username"
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .task(id: addMemberManager.query) {
                try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
                guard !Task.isCancelled else { return }
                await addMemberManager.search(authManager: authManager, excluding: existingMemberIDs)
            }
        }
    }
}

struct ResultsListView: View {
    
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @Environment(\.dismiss) private var dismiss
    
    let results: [UserProfile]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(results) { user in
                    selectUserView(member: user) { picked in
                        receiptManager.members.append(SplitMember(user: picked, amount: 0))
                        receiptManager.evenlySplit = false
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }
}

struct AddMemberEmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(ConstantValues.textGrayColor)
            
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(ConstantValues.textBlackColor)
            
            Text(subtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(ConstantValues.textGrayColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
