//
//  ExpandButtonValues.swift
//  Lion Spell
//
//  Created by Kush Patel on 2/8/26.
//


/*
 Hints view shows the view when the show hints toggle is enabled
 
 the file contains the view for total points, word and panagram count with a navigation stack, the view also contians the count of words based on length and navigation stack for view of the word count and starting letters for each lenght 4-9 lenght words
 
 */

import SwiftUI


struct LenghtCountButtonValues: Identifiable{
    let id = UUID()
    let icon: String
    let title: String
    let count: Int
    let LetterWordsDictionary: [Character: Int]
    
}

struct TotalWordsCountValue: Identifiable{
    let id = UUID()
    let title: String
    let subtitle: String
    let wordcount: Int
    let icon: String
    let wordList: [String]
    
}


// Hints view
struct HintsView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    


    var body: some View{
        VStack{
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.gray.opacity(0.30))
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 400, height: 75)
                .overlay(
                    HStack{
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.yellow.opacity(0.40))
                            .stroke(Color.gray, lineWidth: 1)
                            .frame(width: 50, height: 50)
                            .background(
                                (Image(systemName: "star.fill"))
                                    .font(.system(size: 25))
                                    .foregroundColor(.yellow)
                            )
                        VStack{
                            Text("Points")
                                .foregroundStyle(Color.white)
                                .font(.system(size: 20, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("Total possible points")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.gray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        Text("\(gameViewModel.totalPossiblePoints)")
                            .foregroundStyle(Color.yellow)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                        
                        
                        
                    }
                        .padding(.leading)
                        .padding(.trailing)
                    
                )
            //WordCount View (showing total words and panagram)
            WordCountView()
            
            //wordsLenghtView (shows count of words and the starting letters of each word)
            WordLenghtView()
            
            
        }
        .padding(.top)
        
    }
}




struct WordCountView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    var WordCountButton: [TotalWordsCountValue] {
        [
            TotalWordsCountValue(
                title: "Words", subtitle: "All legal Words", wordcount: gameViewModel.totalWords, icon: "text.word.spacing",
                wordList: gameViewModel.validWords
            ),
            TotalWordsCountValue(
                title: "Pangrams", subtitle: "Words using all letters", wordcount: gameViewModel.toalPanagram, icon: "circle.grid.cross.fill",
                wordList: gameViewModel.totalPanagramWords
            )
        ]
    }
    
    var body: some View {
        VStack(){
            
            // for each to show the total word count and panagram count
            ForEach(WordCountButton){ wordcountButtonValues in
                NavigationLink{
                    WordsView( wordCount: wordcountButtonValues.wordcount, Letters: nil, wordList: wordcountButtonValues.wordList)
                        .navigationTitle("")
                        .toolbar{
                            ToolbarItem(placement: .principal){
                                Text(wordcountButtonValues.title)
                                    .foregroundStyle(Color.white)
                                    .font(.system(size: 25, weight: .bold, design: .rounded))
                            }
                        }
                } label: {
                    TotalWordButtonView(
                        title: wordcountButtonValues.title,
                        subtitle: wordcountButtonValues.subtitle,
                        count: wordcountButtonValues.wordcount,
                        icon: wordcountButtonValues.icon
                        
                    )
                }
            }
        }
    }
}

// button view for the wordCount buttons


struct TotalWordButtonView: View {
    let title : String
    let subtitle : String
    let count: Int
    let icon: String
    
    var body: some View {
        VStack{
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.gray.opacity(0.30))
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 400, height: 75)
                .overlay(
                    HStack{
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.yellow.opacity(0.40))
                            .stroke(Color.gray, lineWidth: 1)
                            .frame(width: 50, height: 50)
                            .background(
                                (Image(systemName: icon))
                                    .font(.system(size: 25))
                                    .foregroundColor(.yellow)
                            )
                        VStack{
                            Text(title)
                                .foregroundStyle(Color.white)
                                .font(.system(size: 20, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(subtitle)
                                .font(.system(size: 12))
                                .foregroundStyle(Color.gray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        Text(String(count))
                            .foregroundStyle(Color.yellow)
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.gray)
                            .font(.system(size: 20, weight: .light, design: .rounded))
                        
                    }
                        .padding(.leading)
                        .padding(.trailing)
                    
                    
                )
                
        }
    }
}


struct WordLenghtView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel

    
    var LetterButtons: [LenghtCountButtonValues] {
        
        [
            LenghtCountButtonValues(
                icon: "4.circle.fill", title: "4-Letter Words", count: gameViewModel.fourcountwords, LetterWordsDictionary: gameViewModel.fourletterwords
            ),
            LenghtCountButtonValues(
                icon: "5.circle.fill", title: "5-Letter Words", count: gameViewModel.fivecountwords, LetterWordsDictionary: gameViewModel.fiveletterwords
            ),
            LenghtCountButtonValues(
                icon: "6.circle.fill", title: "6-Letter Words", count: gameViewModel.sixcountwords, LetterWordsDictionary: gameViewModel.sixletterwords
            ),
            LenghtCountButtonValues(
                icon: "7.circle.fill", title: "7-Letter Words", count: gameViewModel.sevencountwords, LetterWordsDictionary: gameViewModel.sevenletterwords
            ),
            LenghtCountButtonValues(
                icon: "8.circle.fill", title: "8-Letter Words", count: gameViewModel.eightcountwords, LetterWordsDictionary: gameViewModel.eightletterwords
            ),
            LenghtCountButtonValues(
                icon: "9.circle.fill", title: "9-Letter Words", count: gameViewModel.ninecountwords, LetterWordsDictionary: gameViewModel.nineletterwords
            )
            
        ]
    }
    
    var body: some View {
        VStack(){
            Text("\(Image(systemName: "chart.bar.fill")) WORDS BY LENGHT")
                .frame(maxWidth: 400, alignment: .leading)
                .font(.system(size: 16, weight: .bold))
                .textCase(.uppercase)
                .tracking(1.5)
                .foregroundColor(Color.yellow)
                .padding(.top)
            
            ForEach(LetterButtons){ letterButtonValue in
                NavigationLink{
                    WordsView(wordCount: letterButtonValue.count, Letters: letterButtonValue.LetterWordsDictionary, wordList: nil)
                        .navigationTitle("")
                        .toolbar{
                            ToolbarItem(placement: .principal){
                                Text(letterButtonValue.title)
                                    .foregroundStyle(Color.white)
                                    .font(.system(size: 25, weight: .bold, design: .rounded))
                            }
                        }
                                
                } label: {
                    LenghtCountButtonView(
                        icon: letterButtonValue.icon,
                        title: letterButtonValue.title,
                        count: letterButtonValue.count,
                        
                    )
                }
               
                .buttonStyle(PlainButtonStyle())
                
                
            }
        }
       
        
    }
    
}


struct LenghtCountButtonView: View {
    

    let icon : String
    let title : String
    let count: Int
    
    var body: some View {
        VStack{
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.gray.opacity(0.30))
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 400, height: 60)
                .overlay(
                    HStack{
                        (Image(systemName: icon))
                            .font(.system(size: 20))
                            .foregroundStyle(Color.white)
                        Text(title)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(String(count))
                            .foregroundStyle(Color.yellow)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .background(
                                Capsule()
                                    .fill(Color.yellow.opacity(0.40))
                                    .stroke(Color.gray.opacity(1), lineWidth: 2)
                                    .frame(width:50 , height: 30)
                                
                            )
                            .padding(.trailing)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.gray)
                            .font(.system(size: 20, weight: .light, design: .rounded))
                        
                        
                        
                        
                    }
                        .padding(.leading)
                        .padding(.trailing)
                    
                )
        
        }
        
        
    }
    
    
}




struct WordsView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    let wordCount: Int
    let Letters: [Character: Int]?
    let wordList: [String]?
    
    var body: some View {
        ZStack{
            BackgroundColor.ignoresSafeArea()
            VStack{
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.gray.opacity(0.50))
                    .stroke(Color.gray, lineWidth: 1)
                    .frame(width: 400, height: 75)
                    .overlay {
                        Text(Letters != nil ? "Total Possible Words \(wordCount)" : "Total Words \(wordCount)")
                        
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            
                    }
                ScrollView(.vertical){
                    VStack(spacing: 20){
                        if let Letters = Letters {
                            ForEach(Array(Letters.keys), id: \.self){ letter in
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.gray.opacity(0.50))
                                    .frame(maxWidth: .infinity, alignment: .top)
                                    .frame(height: 75)
                                
                                    .overlay {
                                        HStack(spacing: 60){
                                            Text("\(String(letter).uppercased())")
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundColor(.white)
                                            Spacer()
                                            Text("\(Letters[letter] ?? 0)")
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundColor(.white)
                                        }
                                        .padding(.horizontal, 30)
                                        
                                    }
                                
                                
                            }
                        }
                        else if let wordList = wordList {
                            ForEach(wordList, id: \.self){ words in
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.gray.opacity(0.50))
                                    .frame(maxWidth: .infinity, alignment: .top)
                                    .frame(height: 75)
                                    
                                    .overlay {
                                        Text("\(String(words).uppercased())")
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                            
                                    }
            
                            }
                        }
                    }
                    
                }
                .padding(.horizontal, 20)
                .padding(.top)
                  
            }
            .padding(.top)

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



#Preview {
    HintsView()
        .environment(GameViewModel())
}
