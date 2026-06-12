//
//  GameSettings.swift
//  Lion Spell
//
//  Created by Kush Patel on 2/4/26.
//


import SwiftUI

struct pickerValues: Identifiable {
    var id = UUID()
    var icon: String
    var title: String
    var getValue: () -> String
    var setValue: (String) -> Void
    var option: [String]
    
}

struct GameSettingsView: View {
    
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    var body: some View{
        
        NavigationStack{
            ZStack{
                BackgroundColor.ignoresSafeArea()
                ScrollView(.vertical){
                    
                    VStack{
                        //Game Settings Text and Languages
                        Languages(gameViewModel: gameViewModel)
                        
                        //Dificulty Level
                        //DificultyLevels(gameViewModel: gameViewModel)
                        
                        //Game ASSISTANCE TEXT AND HOW HINTS BOX
                        GameAssistanceBox(gameViewModel: gameViewModel)
                        
                        
                        // calls the hints view if showHints is true
                        if gameViewModel.showHints{
                            HintsView()
                            
                        }
                        
                    }
                }
                
                
                
            }
        }
    }
    
    // sets the background color
    let BackgroundColor: LinearGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0, green: 0.173, blue: 0.341),
            Color(red: 0.133, green: 0.298, blue: 0.463)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

}

// title of settings view
// struct for language and difficulty picker
struct Languages : View{
    @Bindable var gameViewModel: GameViewModel
    
    var PickerValuesArray: [pickerValues] {[
        pickerValues(icon: "globe", title: "Language", getValue: { gameViewModel.selectedLanguge.rawValue },
                     setValue: {selectedlangue in
                         if let languages = Language(rawValue: selectedlangue) {
                             gameViewModel.UpdateLanguage(language: languages)
                         }},
                     option: Language.allCases.map { $0.rawValue },
                    ),
        pickerValues(icon: "character.textbox", title: "Difficulty Level",
                     getValue: {gameViewModel.selectedDifficulty.rawValue},
                     setValue: {selectedDifficulty in
                         if let difficutylevel = Levels(rawValue: selectedDifficulty) {
                             gameViewModel.UpdateDifficultyLevel(level: difficutylevel)
                         }
                    },
                     option: Levels.allCases.map { $0.rawValue },
                )
    ]}
   
    var body: some View{
            VStack(alignment: .leading){
                Text("\(Image(systemName: "gearshape.fill")) GAME SETTINGS")
                    .font(.system(size: 16, weight: .bold))
                    .textCase(.uppercase)
                    .tracking(1.5)
                    .foregroundColor(Color.yellow)
                    .padding(.leading)
                ForEach (PickerValuesArray){ pickervalue in
                    HStack{
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.gray.opacity(0.30))
                            .stroke(Color.gray, lineWidth: 1)
                            .frame(width: 400, height: 100)
                            .overlay(
                                VStack{
                                    Text("\(Image(systemName: pickervalue.icon)) \(pickervalue.title)")
                                        .foregroundStyle(Color.white)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    // gets the picker value and if it changes the variable in gameview updates based on individual picker
                                    Picker("\(pickervalue.title)", selection: Binding(
                                        get: {pickervalue.getValue()
                                        }, set: { UpdatedValue in
                                            pickervalue.setValue(UpdatedValue)
                                        })) {
                                            ForEach(pickervalue.option, id: \.self) { options in
                                                Text(options.capitalized)
                                                
                                            }
                                        }
                                    
                                }
                                    .frame(width: 375, height: 100)
                                    .pickerStyle(.segmented)
                                    .onAppear{
                                        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(Color.yellow)
                                        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.black], for: .normal)
                                    }
                                
                                
                            )
                    }
                }
                .padding(.leading)
                .padding(.trailing)
                
            
            }
            .padding(.top)
            
           
    }
 
}

// Hints toogle view
// game assistante title
struct GameAssistanceBox: View{
    
    @Bindable var gameViewModel: GameViewModel
   
    var body: some View{
        
    VStack{
        Text("\(Image(systemName: "questionmark.circle.fill")) GAME ASSISTANCE")
            .frame(maxWidth: 400, alignment: .leading)
            .font(.system(size: 16, weight: .bold))
            .textCase(.uppercase)
            .tracking(1.5)
            .foregroundColor(Color.yellow)

        
        
        RoundedRectangle(cornerRadius: 15)
            .fill(Color.gray.opacity(0.30))
            .stroke(Color.gray, lineWidth: 1)
            .frame(width: 400, height: 100)
            .overlay(
                HStack{
                    (Image(systemName: "lightbulb"))
                        .font(.system(size: 24))
                        .foregroundStyle(Color.white)
                    VStack{
                        Text("Show Hints")
                            .foregroundStyle(Color.white)
                            .font(.system(size: 25, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("View available words and statistics")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // gets the hints toogle value and if it changes the variable in gameview updates
                    Toggle("", isOn: Binding(
                        get: {gameViewModel.showHints
                        }, set: {bool in
                            gameViewModel.SetShowHints(setBool: bool)
                        }))
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(.yellow)
                }
                .padding(.leading)
                .padding(.trailing)
                    
            )
                    
        }
        .padding(.top)
    
    }
}

#Preview {
    GameSettingsView()
        .environment(GameViewModel())
        
}

