//
//  Solutions.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/23/26.
//

import Foundation


struct Solutions: Codable{
    
    let solutions: Solution
    
    init(){
        guard
            let url = Bundle.main.url(forResource: "Solutions", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode(Solution.self, from: data)
            
                
        else {
            // Safe fallback (no crash)
            // This shouldn't happen
            solutions = [:]
            return
        }
        
        solutions = decoded
              
    }
        
    static let allSolutionPieces = Solutions()
}

