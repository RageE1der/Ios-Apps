//
//  AddMemberManager.swift
//  SplitPay
//
//  Created by Kush Patel on 4/18/26.
//

import Foundation

@Observable
class AddMemberManager {
    
    var query: String = ""
    var usersResults: [UserProfile] = []
    var isSearching: Bool = false
        
    func search(authManager: AuthManager, excluding existingUsers: [UUID]) async {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            usersResults =  []
            isSearching = false
            return
        }
        
        isSearching = true
        
        guard let getUsers = await authManager.searchUsers(query: trimmedQuery) else { return }
               
        let excludedUsers = Set(existingUsers)
        usersResults = getUsers.filter { !excludedUsers.contains($0.id) }
        isSearching = false
    }

}
