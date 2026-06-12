//
//  AuthModel.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import Foundation


struct SignupRequest: Codable {
    let email: String
    let password: String
}


struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct TokenResponse: Codable {
    let accessToken: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
    }
}

struct User: Codable {
    let id: String
    let email: String
}
