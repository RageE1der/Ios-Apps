//
//  GeminiAPI.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import Foundation
import Supabase

final class GeminiAPI {
    
    private let maxRetries = 3
    private let delay: Double = 2
    
    func getReceiptData(receiptString: [String]) async throws -> Receipts {
        let ReceiptText = receiptString.joined(separator: "\n")
        var catchError: AIErrors?
        guard !ReceiptText.isEmpty else {
            throw AIErrors.apiError("No receipt text found")
        }
        
        for attempt in 0..<maxRetries {
            do {
                let receiptResponse = try await parseAPIData(ReceiptText: ReceiptText)
                return receiptResponse
            } catch let error as AIErrors {
                catchError = error
                guard attempt < maxRetries - 1 else { break }
                try await Task.sleep(for: .seconds(delay))
            }
        }

        let finalError = catchError ?? AIErrors.apiError("Max retries exceeded")
        throw finalError
    }
    
    func parseAPIData(ReceiptText: String) async throws -> Receipts {
        guard (try? await client.auth.session) != nil else {
            throw AIErrors.apiError("No active session")
        }
        
        let ReceiptBody: [String: String] = ["ocrText": ReceiptText]
        let ReceiptData = try JSONEncoder().encode(ReceiptBody)
        
        do {
            let response:  APIResponse = try await client.functions
                .invoke("parseReceipt", options: FunctionInvokeOptions(body: ReceiptData))
            guard response.success, let receipt = response.receipt else {
                throw AIErrors.apiError(response.error ?? response.message ?? "Failed to parse receipt")
            }
            
            return receipt
            
        } catch let error as HTTPError {
            print(String(data: error.data, encoding: .utf8) ?? "HTTP error: \(error)")
            throw error
        } catch {
            print("\(error)")
            throw error
        }
    }
}
