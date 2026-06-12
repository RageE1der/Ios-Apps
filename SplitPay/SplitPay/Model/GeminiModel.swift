//
//  GeminiModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import Foundation


enum AIErrors: Error {
    case invalideResponse
    case failedToParse(String)
    case apiError(String)
    
    var errorDescription: String {
        switch self {
        case .invalideResponse: return "Invalide resposne from Gemini"
        case .failedToParse(let error): return "Failed to parse receipt: \(error)"
        case .apiError(let error): return "Gemini API error: \(error)"
        }
    }
}



