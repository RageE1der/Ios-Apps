//
//  AcctionButton.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI

struct ButtonVales: Identifiable{
    let id = UUID()
    let name: String
    let icon: String
    let shape: GameButton.ButtonShape
    let action: () -> Void
    let active: Bool
    let activeColor: Color
}

struct ActionButton: View{
    
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    @State private var ShowSettingsSheet = false
    
    
    var TopButtons: [ButtonVales] {
        [
            ButtonVales(
                name: "DELETE",
                icon: "delete.left.fill",
                shape: .rectangular,
                action: {gameViewModel.DeleteLetter()},
                active: gameViewModel.canDelete,
                activeColor: Color.gray
                
            ),
            ButtonVales(
                name: "SUBMIT",
                icon: "checkmark.circle.fill",
                shape: .rectangular,
                action: {gameViewModel.SubmitLetters()},
                active: gameViewModel.canSubmit,
                activeColor: Color.green
                
            )
        ]
    }
    
    var BottomButtons: [ButtonVales] {
        [

            ButtonVales(
                name: "New Game",
                icon: "arrow.clockwise",
                shape: .circular,
                action:{gameViewModel.StartNewGame()},
                active: true,
                activeColor: Color.white
                
                
            ),
            ButtonVales(
                name: "Settings",
                icon: "gearshape",
                shape: .circular,
                action:{ShowSettingsSheet = true},
                active: true,
                activeColor: Color.white
                
                
            )
           
        ]
    }
   
    
    var body: some View {
        
        VStack(spacing: 50){
            HStack(spacing: 200){
                ForEach(TopButtons){ buttonValue in
                    GameButton(
                        name : buttonValue.name,
                        icon: buttonValue.icon,
                        shape: buttonValue.shape,
                        isActive: buttonValue.active,
                        action: buttonValue.action,
                        activeColor: buttonValue.activeColor,
                        
                    )
                    
                }
                .padding(.trailing, 15)
                .padding(.leading, 15)
                .padding(.top)
            }
           
           
            
            
            HStack(spacing: 150){
                GameButton(
                    name: "Shuffle",
                    icon:"arrow.trianglehead.2.clockwise.rotate.90",
                    shape: .circular,
                    isActive: true,
                    action: { gameViewModel.ShuffleLetters() },
                    activeColor: Color.white,
                        
                )
                HStack{
                    ForEach(BottomButtons){ buttonValue in
                        GameButton(
                            name : buttonValue.name,
                            icon: buttonValue.icon,
                            shape: buttonValue.shape,
                            isActive: buttonValue.active,
                            action: buttonValue.action,
                            activeColor: buttonValue.activeColor,

                        )
                }
                
                    
                }
                
                
            }
          
            
        }
        .sheet(isPresented: $ShowSettingsSheet){
            GameSettingsView()
        }
        
    }
    
}

struct GameButton: View{
    let name: String
    let icon : String
    let shape : ButtonShape
    let isActive: Bool
    let action: () -> Void
    let activeColor: Color
    
    enum ButtonShape {
        case rectangular
        case circular
    }
    
    var body: some View {
        Button(
            action: { action()
            }) {
            VStack{
                Group{
                    switch shape {
                    case .rectangular:
                        
                        Image(systemName: icon)
                            .foregroundStyle(isActive ? Color.white :Color.gray)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(isActive ? activeColor : Color.gray.opacity(0.50))
                                    .stroke(isActive ? activeColor : Color.gray, lineWidth: 2)
                                    .frame(width: 50, height: 50)
                            )
                            .padding(.bottom, 15)
                        
                        Text(String(name))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(isActive ? activeColor : Color.white)
                            .shadow(radius: 4)
                            .foregroundStyle(isActive ? Color.white : Color.gray)
                        
                        
                    case .circular:
                    
                        Image(systemName: icon)
                            .foregroundStyle(activeColor)
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .background(
                                Circle()
                                .fill(Color.gray.opacity(0.25))
                                .stroke(Color.gray, lineWidth: 1)
                                .frame(width: 75, height: 50)
                            )
                            .padding(.bottom, 10)
                        
                            
                        Text(String(name))
                            .font(.system(size: 12))
                            .foregroundStyle(Color.white)
                            .shadow(radius: 4)
                            .foregroundStyle(activeColor)
                    }
                    
                }
            }
            .padding()
            .frame(alignment: .center)
            
        }
        .disabled(!isActive)
    }
    
}

#Preview {
    ActionButton()
        .environment(GameViewModel())
}

