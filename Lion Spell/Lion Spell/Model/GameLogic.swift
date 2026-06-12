//
//  GameLogic.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import Foundation


//struct to  return of panagram list and count
struct ValidPanagram {
    let panagramWord: [String]
    let panagramCount: Int
}

//struct to return values for the word count and leght count
struct WordCountByLenghtStruct{
    let fourletterwords: [Character: Int]
    let fiveletterwords: [Character: Int]
    let sixletterwords: [Character: Int]
    let sevenletterwords: [Character: Int]
    let eightletterwords: [Character: Int]
    let nineletterwords: [Character: Int]
    let fourletterwordcount: Int
    let fiveletterwordcount: Int
    let sixletterwordcount: Int
    let sevenletterwordcount: Int
    let eightletterwordcount: Int
    let nineletterwordcount: Int

}


struct GameLogic{
    
    var RequiredLetterIndex: Int
    
    //Genereate 5 ramdon Letters
    
    //Check if 5 ramdon Letters can make a word in the JSON file if not regenerate the letters
    
    func GenerateNewLetters(wordsList: [String], RandomLetterCount: Int) -> [Character]{
        
        
        var letterArray: [Character] = []
        
       
        
        repeat {
            letterArray = GenerateRandomLetters(letterlimit: RandomLetterCount)
            
        } while (!CanMakeValidWord(letterArray: letterArray, wordsList: wordsList))
        
        return letterArray
        
    }
    
    
    func GenerateRandomLetters(letterlimit: Int) -> [Character]{
        let alphabet  = "abcdefghijklmnopqrstuvwxyz"
        
        return Array(alphabet.shuffled().prefix(letterlimit))
        
    }
    
    
    func CanMakeValidWord(letterArray: [Character], wordsList: [String]) -> Bool{
        let ValidWord = GetValidWord(letterArray: letterArray , wordsList: wordsList)
        return !ValidWord.isEmpty
        
    }
    
    func GetValidWord(letterArray: [Character], wordsList: [String]) -> [String] {
        
        let RequiredLetter = letterArray[RequiredLetterIndex]
        var validWord: [String] = []
        
        let letterArraySet = Set(letterArray)
               
                    
        
        for word in wordsList  {
            
            if word.contains(RequiredLetter) && word.allSatisfy({letterArraySet.contains($0)}){
                 validWord.append(word)
                
            }
            
        }
            //print(validWord)
            return validWord
                
    }
    
    
    
    func shuffle(letters: [Character]) -> [Character]{
    
        let RequiredLetter = letters[RequiredLetterIndex]
        var ShuffleCurrentLetter = letters
        ShuffleCurrentLetter.remove(at: RequiredLetterIndex)
        ShuffleCurrentLetter.shuffle()
        ShuffleCurrentLetter.insert(RequiredLetter, at: RequiredLetterIndex)
        return ShuffleCurrentLetter
        
    }
    
    func CanSubmit(MadeWord: String, validWord: [String]) -> Bool{
        return validWord.contains(MadeWord) 
    }
    
    func WordPoints(wordMade: String, Letters: [Character])-> Int{
        let BasePoints: Int
        if wordMade.count == 4 {
            BasePoints = 1
        }
        else{
            BasePoints = wordMade.count
        }
        guard Set(wordMade).count == Letters.count else{return BasePoints}

        return BasePoints + 10
        
    }
    
    
    //checks if a word in the list of validwords is a panagram if so it returns the count and the words
    func getPanagram(validWords: [String], CurrentSelectedLetters: [Character]) -> ValidPanagram{
        
        let CurrentSelectedLettersSet = Set(CurrentSelectedLetters)
        
        let PanagramWordList = validWords.filter { words in
            Set(words) == CurrentSelectedLettersSet
        }
        let PanagramCount = PanagramWordList.count
        return ValidPanagram(panagramWord: PanagramWordList, panagramCount: PanagramCount)
        
    }
    
    // function to calcuate total possible points from all the valid words
    func getTotalPoints(validWords: [String], Letters: [Character])-> Int{
        var BasePoints: Int = 0
        let letterCount  = Letters.count
        
        for words in validWords{
            if words.count == 4 {
                BasePoints += 1
            }
            else{
                BasePoints += words.count
            }
            
            if (Set(words).count == letterCount) {
                BasePoints += 10
            }
            
        }
        return BasePoints
    }
    
    // gets the count of words by the lenght and also adds the first letter of the word in a dictinoany and a count of the word
    func getWordCountByLenght(validWords: [String]) -> WordCountByLenghtStruct {
        var fourLetterWords: [Character: Int] = [:]
        var fiveLetterWords: [Character: Int] = [:]
        var sixLetterWords: [Character: Int] = [:]
        var sevenLetterWords: [Character: Int] = [:]
        var eightLetterWords: [Character: Int] = [:]
        var nineLetterWords: [Character: Int] = [:]
        var fourLetterWordCount: Int = 0
        var fiveLetterWordCount: Int = 0
        var sixLetterWordCount: Int = 0
        var sevenLetterWordCount: Int = 0
        var eightLetterWordCount: Int = 0
        var nineLetterWordCount: Int = 0
        
        
        for words in validWords{
            if let startingLetter = words.first{
                if words.count == 4 {
                    
                    fourLetterWords[startingLetter, default: 0] += 1
                    fourLetterWordCount += 1
                }
                
                else if words.count == 5 {
                    
                    fiveLetterWords[startingLetter, default: 0] += 1
                    fiveLetterWordCount += 1
                }
                
                
                else if words.count == 6 {
                    
                    sixLetterWords[startingLetter, default: 0] += 1
                    sixLetterWordCount += 1
                }
                
                
                else if words.count == 7 {
                    
                    sevenLetterWords[startingLetter, default: 0] += 1
                    sevenLetterWordCount += 1
                    
                    
                }
                else if words.count == 8 {
                    
                    eightLetterWords[startingLetter, default: 0] += 1
                    eightLetterWordCount += 1
                    
                }
                else if words.count == 9 {
                    
                    nineLetterWords[startingLetter, default: 0] += 1
                    nineLetterWordCount += 1
                    
                }
            }
        }
//        print("fourLetterWordCount:", fourLetterWordCount)
//        print("fiveLetterWordCount:", fiveLetterWordCount)
//        print("sixLetterWordCount:", sixLetterWordCount)
//        print("sevenLetterWordCount:", sevenLetterWordCount)
//        print("eightLetterWordCount:", eightLetterWordCount)
//        print("nineLetterWordCount:", nineLetterWordCount)

        
        
        return WordCountByLenghtStruct(
            fourletterwords: fourLetterWords,
            fiveletterwords: fiveLetterWords,
            sixletterwords: sixLetterWords,
            sevenletterwords: sevenLetterWords,
            eightletterwords: eightLetterWords,
            nineletterwords: nineLetterWords,
            fourletterwordcount: fourLetterWordCount,
            fiveletterwordcount: fiveLetterWordCount,
            sixletterwordcount: sixLetterWordCount,
            sevenletterwordcount: sevenLetterWordCount,
            eightletterwordcount: eightLetterWordCount,
            nineletterwordcount: nineLetterWordCount

            
        )
    }
    
}
