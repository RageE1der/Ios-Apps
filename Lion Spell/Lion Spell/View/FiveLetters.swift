//
//  FiveLetters.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI


struct FiveLetters: View{
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    
    
    var body: some View{
        
        let Letters = gameViewModel.CurrentSelectedLetters
        let shapesides = gameViewModel.selectedDifficulty.numberOfLetteres
        ZStack{
            
 
                if shapesides == 5{
                    DiamondButtonView(letters: Letters, RequiredLetterIndex: gameViewModel.RequiredLetterIndex, numberOfLetteres: gameViewModel.selectedDifficulty.numberOfLetteres)
                }
                else if shapesides == 6 {
                    PentagonButtonView(letters: Letters, RequiredLetterIndex: gameViewModel.RequiredLetterIndex, numberOfLetteres: gameViewModel.selectedDifficulty.numberOfLetteres)
                }
                else if shapesides == 7 {
                    HexagonButtonView(letters: Letters, RequiredLetterIndex: gameViewModel.RequiredLetterIndex, numberOfLetteres: gameViewModel.selectedDifficulty.numberOfLetteres)
                }
       
        }
            
       
       
    }
    
}

struct DiamondButtonView: View {
    let letters: [Character]
    let RequiredLetterIndex: Int
    let numberOfLetteres: Int
    var body: some View {
        HStack (spacing:20){
            ForEach(0..<2, id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 270)
                    .rotationEffect(.degrees(90))
            }
        }
        .padding(.bottom, 110)
        LettersButton(LetterString: String(letters[RequiredLetterIndex]),  isRequired: true, rotateDegree: 270)
            .rotationEffect(.degrees(90))
        
        HStack(spacing:20){
            ForEach((RequiredLetterIndex+1)..<numberOfLetteres, id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 270)
                    .rotationEffect(.degrees(90))
            }
        }
        .padding(.top, 110)
    }
}

struct PentagonButtonView: View {
    let letters: [Character]
    let RequiredLetterIndex: Int
    let numberOfLetteres: Int
    
    var body: some View {
        HStack (spacing:10){
            ForEach(0..<RequiredLetterIndex, id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 180)
                    .rotationEffect(.degrees(180))
            }
        }
        .padding(.bottom, 145)
        LettersButton(LetterString: String(letters[RequiredLetterIndex]),  isRequired: true, rotateDegree: 0)
        
        HStack(spacing:75){
            ForEach((RequiredLetterIndex+1)..<(letters.count - 1 ), id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 180)
                    .rotationEffect(.degrees(180))
                    
            }
        }
        .padding(.top, 55)
        
        LettersButton(LetterString: String(letters[(letters.count-1)]),  isRequired: false, rotateDegree: 180)
            .rotationEffect(.degrees(180))
            .padding(.top, 180)
    }
}
struct HexagonButtonView: View {
    let letters: [Character]
    let RequiredLetterIndex: Int
    let numberOfLetteres: Int
    
    var body: some View {
       
        LettersButton(LetterString: String(letters[0]),  isRequired: false, rotateDegree: 270)
            .rotationEffect(.degrees(90))
            .padding(.bottom, 185)
        
        HStack (spacing:65){
            ForEach(1..<(RequiredLetterIndex), id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 270)
                    .rotationEffect(.degrees(90))
                
            }
        }
        
        .padding(.bottom, 90)
            

        LettersButton(LetterString: String(letters[RequiredLetterIndex]),  isRequired: true, rotateDegree: 270)
                .rotationEffect(.degrees(90))
       
        HStack (spacing: 65){
            ForEach((RequiredLetterIndex+1)..<(letters.count - 1 ), id: \.self)
            {index in
                LettersButton(LetterString: String(letters[index]),  isRequired: false, rotateDegree: 270)
                    .rotationEffect(.degrees(90))
                
            }
        }
        .padding(.top, 95)

        LettersButton(LetterString: String(letters[(numberOfLetteres-1)]),  isRequired: false, rotateDegree: 270)
            .rotationEffect(.degrees(90))
            .padding(.top, 185)
            .padding(.leading, 1)
    }
}

struct LettersButton: View{
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    let LetterString: String
    let isRequired: Bool
    let rotateDegree: Int
    
    var body: some View {
        Button {
            //TODO update the call for when the button is pressed
            gameViewModel.AddLetters(letter: LetterString)
        } label: {
            PentagonShape(sides: (gameViewModel.selectedDifficulty.ShapeSize))
                .fill(isRequired ?  Color.yellow : Color(red: 0, green: 0.173, blue: 0.341))
                .stroke(isRequired ?  Color.yellow : Color.gray, lineWidth: 2)
               
                .overlay(
                    Text(String(LetterString).uppercased())
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundStyle(isRequired ? Color(red: 0, green: 0.173, blue: 0.341) : Color.white)
                        .rotationEffect(.degrees(Double(rotateDegree)))
                )
                //.border(Color.red, width: 5)
                .frame(width: 100, height: 100)
            
        }
        
    }
    
}


#Preview {
    FiveLetters()
        .environment(GameViewModel())
}

