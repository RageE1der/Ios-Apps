//
//  GridBoard.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/23/26.
//

import SwiftUI

struct GridBoard: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    var gridSize: Int
    
    var body: some View {
        ZStack{
            Rectangle()
                .fill(Color(red: 0.922, green: 0.933, blue: 0.976))
            
            
//            GridLine(gridSize: gridSize)
//                .stroke(.gray, lineWidth: 2)
            
            ShapeOutline(outLineWidth: gameViewModel.GridSize, outLineHeight: gameViewModel.GridSize, cellSize: gameViewModel.cellSize)
                .stroke(.gray, lineWidth: 2)

            
            
            PuzzleView()
        }
        .clipShape(Rectangle())
        .frame(width: CGFloat(gridSize) * gameViewModel.cellSize, height: CGFloat(gridSize) * gameViewModel.cellSize)
    }
}



