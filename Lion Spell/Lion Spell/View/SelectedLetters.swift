//
//  SelectedLetters.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI

struct SelectedLetters: View {
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    var body: some View{
        VStack{
            Text("CURRENT WORD")
                .font(.system(size: 15))
                .foregroundStyle(Color.gray)

            RoundedRectangle(cornerRadius: 15)
                .fill(Color.gray.opacity(0.30))
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 400, height: 65)
                .overlay(
                    selectedLettersView()
                )
            
            if(gameViewModel.CurrentWord.isEmpty ){
                Text("Tap letters to spell a word")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            else if gameViewModel.canSubmit == true {
                Text("\(Image(systemName: "checkmark.circle.fill")) Valid word!")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.green)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            else{
                Text("\(Image(systemName: "info.circle")) \(gameViewModel.CurrentWord.count) letters")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
        }
        .padding(.bottom)
    }
}

struct selectedLettersView: View{
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    var body: some View{
        let selectedLetter = gameViewModel.CurrentWord
        let isrequiredLetter = gameViewModel.CurrentSelectedLetters[gameViewModel.RequiredLetterIndex]
        
        ScrollView(.horizontal){
            HStack{
                ForEach(Array(selectedLetter), id: \.self) {
                    letters in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(letters == isrequiredLetter ? Color.yellow : Color.gray.opacity(0.10))
                        .stroke(Color.gray, lineWidth: 1)
                        .frame(width: 40, height: 55)
                        .overlay{
                            Text(String(letters).uppercased())
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundStyle(letters == isrequiredLetter ? Color(red: 0, green: 0.173, blue: 0.341) : Color.white)
                                
                        }}
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    SelectedLetters()
        .environment(GameViewModel())
        
}

