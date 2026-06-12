//
//  MemberPickerSheetView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/13/26.
//
import SwiftUI

struct MemberPickerSheetView: View {
    let members: [UserProfile]
    let itemID: UUID
    let onSelect: (UserProfile) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    @State private var searchBarText = ""

    private var alreadyAssigned: [UserProfile] {
        receiptManager.assignedItems
            .first(where: { $0.item.id == itemID })?
            .assignees ?? []
    }

    private var availableMembers: [UserProfile] {
        members.filter { member in
            !alreadyAssigned.contains(where: { $0.id == member.id })
        }
    }

    private var filteredMembers: [UserProfile] {
        if searchBarText.isEmpty {
            return availableMembers
        }
        return availableMembers.filter {
            $0.display_name.localizedCaseInsensitiveContains(searchBarText) ||
            $0.username.localizedCaseInsensitiveContains(searchBarText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if filteredMembers.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "person.slash")
                                .font(.system(size: 36))
                                .foregroundStyle(ConstantValues.textGrayColor)
                            Text("No members available")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(ConstantValues.textGrayColor)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(filteredMembers) { member in
                            selectUserView(member: member, onSelect: onSelect)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(ConstantValues.pageBackgroundColor)
            .navigationTitle("Add Person")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { dismiss() }) {
                        Circle()
                            .fill(ConstantValues.pageBackgroundColor)
                            .frame(width: 32, height: 32)
                            .overlay {
                                Image(systemName: "xmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(ConstantValues.textGrayColor)
                            }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ConstantValues.primaryColor)
                    }
                }
            }
            .searchable(
                text: $searchBarText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search members"
            )
        }
    }
}

struct selectUserView: View {
    let member: UserProfile
    let onSelect: (UserProfile) -> Void

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(ConstantValues.primaryColor.opacity(0.15))
                .frame(width: 50, height: 50)
                .overlay {
                    Text(member.display_name.prefix(2).uppercased())
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(ConstantValues.primaryColor)
                }

            VStack(alignment: .leading, spacing: 3) {
                Text(member.display_name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ConstantValues.textBlackColor)

                Text("@\(member.username)")
                    .font(.system(size: 13))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }

            Spacer()

            Button(action: { onSelect(member) }) {
                Circle()
                    .fill(ConstantValues.primaryColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ConstantValues.primaryColor)
                    }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(ConstantValues.whiteColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

