//
//  FoundWords.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI

struct FoundWords: View {
    
    
    var body: some View{
        VStack{
            
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.gray.opacity(0.30))
                    .stroke(Color.gray, lineWidth: 1)
                    .frame(width: 400, height: 100)
                    .overlay(
                        WordView()
                    )

           

        }
        Spacer()
    }
}


struct WordView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel

    var body: some View {
        
            VStack{
                HStack(spacing: 200){
                    HStack{
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.yellow)
                        Text("FOUND WORDS")
                            .foregroundStyle(Color.gray)
                    }
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.gray.opacity(0.30))
                        .frame(width: 35, height: 25)
                        .overlay(
                            Text("\(gameViewModel.FoundWordsList.count)")
                                .foregroundStyle(Color.yellow)
                                
                                .frame(alignment: .center)
                        )
                    
                }
                .font(.system(size: 15))
                .padding(.top)
                Spacer()
                
               
                //TODO THE LOGIC TO SHOW THE WORDS FOUND
                ScrollView(.horizontal){
                    HStack{
                        ForEach(Array(gameViewModel.wordPoints.keys).sorted(), id: \.self){ word in
                            if let points = gameViewModel.wordPoints[word] {
                                if points >= 10{
                                    Text("\(word) \( Image(systemName: "star.fill"))+\(points)")
                                        .foregroundStyle(Color(red: 0, green: 0.173, blue: 0.341))
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .frame(alignment: .center)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 15)
                                                .fill(Color.yellow)
                                                .stroke(Color.yellow, lineWidth: 1)
                                            
                                        )
                                    
                                    
                                }else{
                                    Text("\(word) +\(points)")
                                        .foregroundStyle(Color.white)
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .frame(alignment: .center)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 15)
                                                .fill(Color.gray.opacity(0.30))
                                                .stroke(Color.gray, lineWidth: 1)
                                            
                                        )
                                }
                            }
                        }
                        
                    }
                    
                }
                .padding(.leading)
                .opacity(gameViewModel.FoundWordsList.isEmpty ? 0.0 : 1.0)
                Spacer()
                    
                

            }
    }
    
}

#Preview {
    FoundWords()
        .environment(GameViewModel())
}

