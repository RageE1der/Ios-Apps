//
//  AllWords.swift
//  Lion Spell
//
//  Created by Alfares, Nader on 12/20/25.
//
import Foundation


struct Words: Codable {
    let englishWords: [String]
    let frenchWords: [String]
    let italianWords: [String]
    let germanWords: [String]
    
    enum CodingKeys: String, CodingKey {
        case englishWords
        case frenchWords
        case italianWords
        case germanWords
    }
    
    init() {
        guard
            let url = Bundle.main.url(forResource: "Words", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode(Words.self, from: data)
        else {
            // Safe fallback (no crash)
            // This shouldn't happen
            self.englishWords = []
            self.frenchWords = []
            self.italianWords = []
            self.germanWords = []
            return
        }
        
        self.englishWords = decoded.englishWords
        self.frenchWords = decoded.frenchWords
        self.italianWords = decoded.italianWords
        self.germanWords = decoded.germanWords
    }
    
    static let allWords = Words()
    
}





