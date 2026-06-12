//
//  PentominoesView.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/18/26.
//

import SwiftUI




struct PentominoesView: View {
    @Environment(GameViewModel.self) var gameViewModel : GameViewModel
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    let geometry: GeometryProxy
    let piecewidth: CGFloat
    let pieceheight: CGFloat
    let piececolor: Color
    let piece: Piece
    
    
   
    

   
    var body: some View {
       

        let degree = gameViewModel.pieceslist.contains(piece.outline.name) &&
        (piece.position.orientation == .right ||
         piece.position.orientation == .left ||
         piece.position.orientation == .rightMirrored ||
         piece.position.orientation == .leftMirrored)
        let newWidth = degree ? pieceheight : piecewidth
        let newHeight = degree ? piecewidth : pieceheight
        let outlineWidth = degree ? piece.outline.size.height : piece.outline.size.width
        let outlineHeight = degree ? piece.outline.size.width : piece.outline.size.height
        
        
        
        let dragGesture = DragGesture()
                .onChanged{ value in
                    withAnimation { isDragging = true }
                    dragOffset = value.translation
                    gameViewModel.startDrag(for: piece)
                    
                    
                }
                .onEnded { value in
                    withAnimation { isDragging = false }
                    let finalx = CGFloat(piece.position.x) * gameViewModel.cellSize + gameViewModel.cellSize / 2 + value.translation.width
                    
                    let finaly = CGFloat(piece.position.y) * gameViewModel.cellSize + gameViewModel.cellSize / 2 + value.translation.height
                    gameViewModel.endDrag(at: CGPoint(x: finalx, y: finaly), in: geometry)
                    
                    
                    dragOffset = .zero
                    
                }
            ZStack{
                
                DrawShape(outline: piece.outline.outline, outLineWidth: outlineWidth, outLineHeight: outlineHeight)
                    .foregroundStyle(piececolor)
                

                ShapeOutline(
                    outLineWidth: outlineWidth,
                    outLineHeight: outlineHeight,
                    cellSize: gameViewModel.cellSize)
                
                    .stroke(Color.black, lineWidth: 3)
                    
                
                }
                .clipShape(DrawShape(outline: piece.outline.outline, outLineWidth: outlineWidth, outLineHeight: outlineHeight))
                .frame(width: CGFloat(newWidth), height: CGFloat(newHeight))
                .scaleEffect(x: piece.position.orientation.isMirrored() ? -1 : 1, y: 1)
                .scaleEffect(isDragging ? 1.2 : 1.0)
                .rotationEffect(.degrees(piece.position.orientation.degree))
                .offset(dragOffset)
                .opacity(gameViewModel.opacity(for: piece))
                .position(
                    x: gameViewModel.cellSize * CGFloat(piece.position.x) + piecewidth / 2,
                    y: gameViewModel.cellSize  * CGFloat(piece.position.y) + pieceheight / 2
                )
                .gesture(dragGesture)
                .onTapGesture{
                    gameViewModel.rotatePieces(piece: piece)
                }
                .onLongPressGesture {
                    gameViewModel.MirrorPieces(piece: piece)
                }
              
            
        
       
        
    }
}


//#Preview {
//    PentominoesView(geom)
//        .environment(GameViewModel())
//}
