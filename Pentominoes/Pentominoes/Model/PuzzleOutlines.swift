//
//  PuzzleOutlines.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/20/26.
//

import Foundation


struct PuzzleOutlines: Codable{
    
    let puzzleOutlines: [PuzzleOutline]
    
    init(){
        guard
            let url = Bundle.main.url(forResource: "PuzzleOutlines", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode([PuzzleOutline].self, from: data)
            
                
        else {
            // Safe fallback (no crash)
            // This shouldn't happen
            puzzleOutlines = []
            return
        }
        
        puzzleOutlines = decoded
              
    }
        
    static let allpuzzleOutlines = PuzzleOutlines()
}

