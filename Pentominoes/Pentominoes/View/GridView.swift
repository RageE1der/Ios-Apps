//
//  GridView.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/23/26.
//


import SwiftUI

struct GridView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    
    
    var body: some View {
        GeometryReader { geo in
            
            ZStack(alignment: .top){
                GridBoard(gridSize: gameViewModel.GridSize)
                    
                
                ForEach(Array(gameViewModel.pieces.enumerated()), id: \.offset){ index, piece in
                    
                    let pieceWidth =  CGFloat(piece.outline.size.width) * gameViewModel.cellSize
                    let pieceHeight =  CGFloat(piece.outline.size.height) * gameViewModel.cellSize
                 
                    let pieceColor = gameViewModel.PentominoPiecesColor(piecename: piece.outline.name)
                    PentominoesView(
                        geometry: geo,
                        piecewidth: CGFloat(pieceWidth),
                        pieceheight: CGFloat(pieceHeight),
                        piececolor: pieceColor,
                        piece: piece,
                    )
                }
                
                
            }
        }
    }
}


//#Preview {
//    
//   GridView()
//        .frame(width: 575, height: 600)
//        .environment(GameViewModel())
//}
