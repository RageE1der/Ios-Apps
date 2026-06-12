//
//  ContentView.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI

struct MainView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    var body: some View {
        
        ZStack{
            BackgroundColor.ignoresSafeArea()
            VStack{
                HStack{
                    HeaderTitle()
                    ScoreBoard()
                }
                Spacer()
                        .frame(height: 10)
                SelectedLetters()
                FoundWords()
                ZStack{
                    FiveLetters()
                        .offset(y: -175)
                    
                    ActionButton()
                       
                }
            }
            
            
            
        }
        
    }
    
    let BackgroundColor: LinearGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0, green: 0.173, blue: 0.341),
            Color(red: 0.133, green: 0.298, blue: 0.463)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
}

struct HeaderTitle : View{
    var body: some View{
            VStack(alignment: .leading){
                Text("LION SPELL")
                    .font(.system(size: 27, weight: .black, design: .rounded))
                    .foregroundStyle(Color.white)
                    .frame(alignment: .leading)
                    
                
                
                Text("Nittany Word Challenge")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
                    .frame(alignment: .leading)
            
            }
            .padding(.top)
            .padding(.leading)
    }
 
}

struct ScoreBoard : View{
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    var body: some View{
        
            VStack{
                Text("SCORE")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
                    .frame(alignment: .center)
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.yellow.opacity(0.5), lineWidth: 1)
                    
                    .fill(Color.gray.opacity(0.25))
                    .frame(width: 75, height: 60)
                    .overlay(
                        Text("\(gameViewModel.gameScore)")
                            .foregroundStyle(Color.yellow)
                            .font(.system(size: 35, weight: .bold, design: .rounded))
                            .frame(alignment: .center)
                    )
                    Text("\(gameViewModel.FoundWordsList.count) Words")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
            
                
                
            }
            .padding(.top, 30)
            .padding(.leading, 126)
    }

}





#Preview {
    MainView()
        .environment(GameViewModel())
}
