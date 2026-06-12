//
//  GameViewModel.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import Foundation
import SwiftUI



// enume to get the selected language
enum Language: String, CaseIterable, Identifiable{
    case English, Italian, French, German
    var id: Self {self}
}


// enume to get the selected level, number of letters, requiredletter index based on the selection and shapesize based on selected levele
enum Levels: String, CaseIterable, Identifiable{
    case fiveLetters = "5 Letters"
    case sixLetters = "6 Letters"
    case sevenLetters = "7 Letters"
    var id: Self {self}
    
    var numberOfLetteres: Int{
        switch self{
        case .fiveLetters: return 5
        case .sixLetters: return 6
        case .sevenLetters: return 7
        }
    }
    
    var RequiredLetterIndex: Int {
        switch self{
            case .fiveLetters: return 2
            case .sixLetters: return 2
            case .sevenLetters: return 3
        }
    }
    
    var ShapeSize: Int{
        switch self{
        case .fiveLetters: return 4
        case .sixLetters: return 5
        case .sevenLetters: return 6
        }
    }
    
}


@Observable
class GameViewModel {
    
    var CurrentSelectedLetters: [Character] = []
    var CurrentWord: String = ""
    var FoundWordsList: [String] = []
    var gameScore: Int = 0
    var validWords: [String] = []
    var wordPoints: [String: Int] = [:]
    var totalWords: Int = 0
    var toalPanagram: Int = 0
    var totalPanagramWords: [String] = []
    var totalPossiblePoints: Int = 0
    var RequiredLetterIndex: Int {
        selectedDifficulty.RequiredLetterIndex
    }
    
    var fourcountwords: Int = 0
    var fivecountwords: Int = 0
    var sixcountwords: Int = 0
    var sevencountwords: Int = 0
    var eightcountwords: Int = 0
    var ninecountwords: Int = 0
    var fourletterwords: [Character: Int] = [:]
    var fiveletterwords: [Character: Int] = [:]
    var sixletterwords: [Character: Int] = [:]
    var sevenletterwords: [Character: Int] = [:]
    var eightletterwords: [Character: Int] = [:]
    var nineletterwords: [Character: Int] = [:]
    var showHints: Bool = true
    
    
    
    var gameLogic: GameLogic
    
    //reset game Language change
    var selectedLanguge: Language = .English {
        didSet{
            if oldValue != selectedLanguge{
//                print(oldValue)
//                print(selectedLanguge)
                StartNewGame()
            }
        }
    }
    
    //reset game levels change
    var selectedDifficulty: Levels = .fiveLetters{
        didSet{
            if oldValue != selectedDifficulty {
                gameLogic = GameLogic(RequiredLetterIndex: selectedDifficulty.RequiredLetterIndex)
                StartNewGame()
            }
        }
    }
    

    
  
    
   
    //Inatilaizes NewGame
    init(){
        gameLogic = GameLogic(RequiredLetterIndex: Levels.fiveLetters.RequiredLetterIndex)
        StartNewGame()
    }
    
    
    
    
    
    //StartNewGame
    func StartNewGame() {
        let WordsList = getLanguageType(selectedLanguge)
        CurrentWord = ""
        let newGeneratedLetters =  gameLogic.GenerateNewLetters(wordsList: WordsList, RandomLetterCount: selectedDifficulty.numberOfLetteres)
        CurrentSelectedLetters = newGeneratedLetters
        gameScore = 0
        FoundWordsList = []
        wordPoints.removeAll()
        showHints = false
        validWords =  gameLogic.GetValidWord(letterArray: CurrentSelectedLetters , wordsList: WordsList)
//        print(CurrentSelectedLetters)
//        print(validWords)
      
       
        

        
    }
    
    // returns the lanaguaged based on selected language
    private func getLanguageType(_ language: Language) ->[String] {
        switch language{
        case .English:
            return Words.allWords.englishWords
        
        case .French:
            return Words.allWords.frenchWords
            
        case .Italian:
            return Words.allWords.italianWords
        
        case .German:
            return Words.allWords.germanWords

        }
        
        
    }
    
    
    //ShuffleLetters
    func ShuffleLetters(){
       CurrentSelectedLetters = gameLogic.shuffle(letters: CurrentSelectedLetters)
    }
    
    
    //AddLetters
    func AddLetters(letter: String){
        CurrentWord += letter
    }
    
    //CanDelete
    var canDelete: Bool{
        !CurrentWord.isEmpty
    }
    
    //DeleteLetters
    func DeleteLetter(){
        if !CurrentWord.isEmpty{
            CurrentWord.removeLast()
        }
        else{
            return
        }
    }
    
    //CanSubmit
    var canSubmit: Bool {
        gameLogic.CanSubmit(MadeWord: CurrentWord, validWord: validWords) && !FoundWordsList.contains(CurrentWord)
       
    }
    
    //SubmitLetters
    func SubmitLetters(){
        let points = gameLogic.WordPoints(wordMade: CurrentWord, Letters: CurrentSelectedLetters)
        gameScore += points
        
        wordPoints[CurrentWord] = points
        
        FoundWordsList.append(CurrentWord)
        CurrentWord = ""

    
    }
    
    //Update Language
    func UpdateLanguage(language: Language){
        selectedLanguge  = language
//        print(selectedLanguge)
        
    }
    
    //Update Difficulty
    func UpdateDifficultyLevel(level: Levels){
        selectedDifficulty  = level
//        print(selectedDifficulty)
    }
    
    //Show hints
    func SetShowHints(setBool: Bool){
        showHints = setBool
        if showHints {
            GetHintViewData()
        }
//        print(showHints)
       
    }
    
    //get HintViewData
    func GetHintViewData(){
        totalWords = validWords.count
        totalPossiblePoints = gameLogic.getTotalPoints(validWords: validWords, Letters: CurrentSelectedLetters)
        let panagramResults = gameLogic.getPanagram(validWords: validWords, CurrentSelectedLetters: CurrentSelectedLetters)
        toalPanagram = panagramResults.panagramCount
        totalPanagramWords = panagramResults.panagramWord
        
        getWordCountByLenght(validWords: validWords)
        
    }
    
    
    // gets the word count by lenght
    func getWordCountByLenght(validWords: [String]){
        
        let WordCountByLenght = gameLogic.getWordCountByLenght(validWords: validWords)
        fourcountwords = WordCountByLenght.fourletterwordcount
        fivecountwords = WordCountByLenght.fiveletterwordcount
        sixcountwords = WordCountByLenght.sixletterwordcount
        sevencountwords = WordCountByLenght.sevenletterwordcount
        eightcountwords = WordCountByLenght.eightletterwordcount
        ninecountwords = WordCountByLenght.nineletterwordcount
        
        fourletterwords = WordCountByLenght.fourletterwords
        fiveletterwords = WordCountByLenght.fiveletterwords
        sixletterwords = WordCountByLenght.sixletterwords
        sevenletterwords = WordCountByLenght.sevenletterwords
        eightletterwords = WordCountByLenght.eightletterwords
        nineletterwords = WordCountByLenght.nineletterwords
    }
        
    

}
