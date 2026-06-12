//
//  AuthManager.swift
//  Pokedex
//
//  Created by Nader Alfares on 3/6/26.
//
import Foundation
import SwiftUI


@Observable
class AuthManager {
    //TODO: published properties for authenticated user
    private(set) var accessToken: String?
    private(set) var isAuthenticated = false
    private(set) var accessEmail: String?
    
    //(recommended) use in your views to show an alert for errors
    var errorMessage: String?
    
    //UserDefaults keys
    private let tokenKey = "pokedex_access_token"
    private let userEmailKey = "pokedex_user_email"
    
    init() {
        // immediate login for persisted user credentials
        loadAuthUser()
    }
    
    
    func setUser(email: String, _ token: String) {
        //TODO: set authenticated user's credentials (login)
        self.accessToken = token
        self.accessEmail = email
        self.isAuthenticated = true
        saveToken(token)
        saveUserEmail(email)
    }
    
    func resetAuthState() {
        //TODO: reset propeties of AuthManager (logout)
        self.accessToken = nil
        self.isAuthenticated = false
        deleteToken()
        deleteUserEmail()
    }
    
    // MARK: - Private Methods
    // Helper functions for UserDefualts
    private func loadAuthUser() {
        //TODO: load user credentials from UserDefaults
        if let token =  UserDefaults.standard.string(forKey: tokenKey){
            self.accessToken = token
            self.accessEmail = UserDefaults.standard.string(forKey: userEmailKey)
            self.isAuthenticated = true
        }
    }
    private func saveToken(_ token: String) {
        //TODO: save token in UserDefualts
        UserDefaults.standard.set(token, forKey: tokenKey)
    }
    private func deleteToken() {
        //TODO: save token in UserDefualts
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }
    private func saveUserEmail(_ email: String) {
        //TODO: save user email in UserDefualts
        UserDefaults.standard.set(email, forKey: userEmailKey)
    }
    private func deleteUserEmail() {
        //TODO: delete user email in UserDefualts
        UserDefaults.standard.removeObject(forKey: userEmailKey)
    }
    
}

