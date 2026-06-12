//
//  PuzzleView.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/20/26.
//

import SwiftUI

struct PuzzleView: View{
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    var body: some View {
        GeometryReader{ geometry in
            ZStack{
                ForEach(gameViewModel.puzzlePieces, id: \.name){ puzzle in
                    if (puzzle.name == gameViewModel.selectedView){
                        
                        //will need to again when the pentominoes go on the grid
                        let puzzleWidth = (geometry.size.width / CGFloat(gameViewModel.GridSize)) * CGFloat(puzzle.size.width)
                        let puzzleHeight = (geometry.size.height / CGFloat(gameViewModel.GridSize)) * CGFloat(puzzle.size.height)
                        
                        let puzzleGrid = PuzzleShape(
                            outline: puzzle.outlines,
                            outLineWidth: puzzle.size.width,
                            outLineHeight: puzzle.size.height)
                        
                        ZStack{
                            puzzleGrid
                                .fill(Color(red: 0.447, green: 0.482, blue: 0.557), style: FillStyle(eoFill: true))
                            puzzleGrid
                                .stroke(Color.black, lineWidth: 2)
                            

                           
                            ShapeOutline(
//                                outline: puzzle.outlines,
                                outLineWidth: puzzle.size.width,
                                outLineHeight: puzzle.size.height,
                                cellSize: gameViewModel.cellSize
                            )
                                .stroke(Color.black, lineWidth: 1.5)
                                
                        }
                        .clipShape(puzzleGrid)
                        .frame(width: CGFloat(puzzleWidth), height: CGFloat(puzzleHeight))
                    }
                    
                    
                }

                
            }
               .frame(width: geometry.size.width, height: geometry.size.height)
        }
        
    }
}

#Preview {
    PuzzleView()
        .environment(GameViewModel())
}

