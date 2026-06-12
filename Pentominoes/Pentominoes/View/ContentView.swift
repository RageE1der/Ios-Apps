//
//  ContentView.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/16/26.
//

import SwiftUI

struct ButtonValues: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let action: () -> Void
    var disable: Bool = false
}

struct ContentView: View {
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    var body: some View {
        ZStack{
            BackgroundColor.ignoresSafeArea()

            ImageView()
                .padding(.top, 20)
            
            ActionButtonViews()
                .padding(.top, 250)
            
        }
    }
    
    let BackgroundColor: LinearGradient = LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.2, green: 0.098, blue: 0.306),
                Color(red: 0.161, green: 0.082, blue: 0.263)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
}


struct ImageView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel

    let imageFileNames = ["FreeBoard", "6x10","5x12", "OneHole","FourNotches", "FourHoles","13Holes", "Flower"]
    var selectedGridView: String? = nil
    var body: some View {
        HStack(alignment: .top){
            VStack {
                ForEach(0..<imageFileNames.count/2, id: \.self) { index in
                    Button{
                        gameViewModel.SelectedGridView(puzzlename: imageFileNames[index])
                    } label: {
                        Image(imageFileNames[index])
                            .resizable()
                            .frame(width: 150, height: 150)
                            .overlay(
                                Rectangle()
                                    .strokeBorder(gameViewModel.selectedView == imageFileNames[index] ? Color.blue : Color.clear, lineWidth: 10)
                            )
                    }
                }
            }
            Spacer()
            
            VStack{
                Text("PENTONIMOES")
                    .font(.system(size: 50, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [
                            Color(red: 0, green: 0.737, blue: 0.914),
                            Color(red: 0.737, green: 0.275, blue: 0.898)
                            
                        ],
                                       startPoint: .leading,
                                       endPoint: .trailing)
                    )
                    .padding(.bottom, 50)
                
                    GridView()
                        

                Spacer()
            }
            
            Spacer()
            VStack {
                ForEach(imageFileNames.count/2..<imageFileNames.count, id: \.self) { index in
                    Button{
                        gameViewModel.SelectedGridView(puzzlename: imageFileNames[index])
                    } label: {
                        Image(imageFileNames[index])
                            .resizable()
                            .frame(width: 150, height: 150)
                            .overlay(
                                Rectangle()
                                    .strokeBorder(gameViewModel.selectedView == imageFileNames[index] ? Color.blue : Color.clear, lineWidth: 10)
                            )
                    }
                }
            }
        }
    }
}



struct ActionButtonViews: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
   var buttonValues: [ButtonValues]{
        [
            ButtonValues(name: "Reset", icon: "arrow.counterclockwise.circle.fill", color: Color(red: 1, green: 0.369, blue: 0.29), action: gameViewModel.resetGame, disable : false),
            ButtonValues(name: "Solve", icon: "sparkles.2", color: Color(red: 0.29, green: 0.518, blue: 0.588), action: gameViewModel.Solve, disable : gameViewModel.selectedView == "FreeBoard")
        ]
    }
    
    var body: some View {
        HStack(){
            ForEach(buttonValues, id: \.name) { button in
                Button{
                    button.action()
                } label: {
                    RoundedRectangle(cornerRadius: 15)
                        .frame(width: 150, height: 75)
                        .foregroundStyle(button.color)
                        .overlay(
                            Text("\(Image(systemName: button.icon)) \(button.name)")
                                .foregroundStyle(Color(.white))
                                .font(.system(size: 25, weight: .bold, design: .rounded))
                        )
                }
                .disabled(button.disable)
                .opacity(button.disable ? 0.5 : 1.0)
               
                if button.name == "Reset"{
                    Spacer()
                }
                
            }
   
            
        }
        
    }
}

    
#Preview {
    ContentView()
        .environment(GameViewModel())
}
