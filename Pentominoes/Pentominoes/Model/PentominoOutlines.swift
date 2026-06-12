//
//  PentominoOutlines.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/18/26.
//

import Foundation


struct PentominoOutlines: Codable{
    
    let Outlines: [PentominoOutline]
    
    init(){
        guard
            let url = Bundle.main.url(forResource: "PentominoOutlines", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode([PentominoOutline].self, from: data)
            
                
        else {
            // Safe fallback (no crash)
            // This shouldn't happen
            Outlines = []
            return
        }
        
        Outlines = decoded
              
    }
        
    static let allPentominoOutlines = PentominoOutlines()
}

