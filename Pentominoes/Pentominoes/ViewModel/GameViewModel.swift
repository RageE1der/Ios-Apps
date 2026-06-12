//
//  GameViewModel.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/18/26.
//
import Foundation
import SwiftUI



@Observable
class GameViewModel {
    
    var pieces: [Piece] = []
    var puzzlePieces: [PuzzleOutline] = []
    var selectedView: String = ""
    var selectedPiece: Piece?
    var solutions: Solution = [:]
    
    var draggedPentominoPieces: Piece?
    var draggedPentominoPiecesPosition: Position?
    var GridSize: Int = 14
    var cellSize: CGFloat = 40
    
    var pieceslist: [String] = ["U", "P"]
   
    
    
    init(){
        pieces = PentominoOutlines.allPentominoOutlines.Outlines.map {Piece(outline: $0)}
        solutions = Solutions.allSolutionPieces.solutions
        puzzlePieces = PuzzleOutlines.allpuzzleOutlines.puzzleOutlines
        selectedView = "FreeBoard"
        defaultPosition()
        
    }
    
    // reset game
    
    
    //solve
    
    //selectview
    
    
    func SelectedGridView(puzzlename: String) {
        selectedView = puzzlename
        defaultPosition()
    }
    
    //load gridview
    // load pieces color
    func PentominoPiecesColor(piecename: String) -> Color {
        switch piecename {
        case "X":
            return Color(red: 1, green: 0.4, blue: 0.8)
        case "P":
            return Color(red: 0.404, green: 0.898, blue: 0.894)
        case "F":
            return Color(red: 1, green: 0.302, blue: 0.302)
        case "W":
            return Color(red: 0.502, green: 1, blue: 0.702)
        case "Z":
            return Color(red: 0.8, green: 0.302, blue: 1)
        case "U":
            return Color(red: 1, green: 0.898, blue: 0.2)
        case "V":
            return Color(red: 0.6, green: 0.302, blue: 1)
        case "T":
            return Color(red: 1, green: 0.502, blue: 0.004)
        case "L":
            return Color(red: 0.306, green: 0.898, blue: 0.396)
        case "Y":
            return Color(red: 0.204, green: 0.8, blue: 0.796)
        case "N":
            return Color(red: 0.898, green: 0.6, blue: 0.2)
        case "I":
            return Color(red: 0.2, green: 0.6, blue: 1)
        default:
            return Color(red: 1, green: 1, blue: 1)
        }
    }
        
    
    //defaul posotion of each shape
    func defaultPosition(){
        let row = [2, 6, 10, 14]
        let col1 = 15
        let col2 = 19
        let col3 = 24
        
        for index in 0..<4 {
            pieces[index].position.x = row[index]
            pieces[index].position.y = col1
            pieces[index].position.orientation = .up
        }
        for index in 4..<8 {
            pieces[index].position.x = row[index - 4]
            pieces[index].position.y = col2
            pieces[index].position.orientation = .up
            
        }
        for index in 8..<pieces.count {
            pieces[index].position.x = row[index - 8]
            pieces[index].position.y = col3
            pieces[index].position.orientation = .up
            
        }
        
        
    }
        
    func startDrag(for piece: Piece) {
        draggedPentominoPieces = piece
        draggedPentominoPiecesPosition = piece.position
        selectedPiece = piece
        
    }
    
    // end dragging of pecies
    func endDrag(at location: CGPoint, in geometry: GeometryProxy)  {
        
        guard let draggedPiece = draggedPentominoPieces else {return}
 
        let x = Int(location.x / cellSize)
        let y = Int(location.y / cellSize)
        
        

        movePiece(draggedPiece, to: x, y: y)

        self.draggedPentominoPieces = nil
        self.draggedPentominoPiecesPosition = nil
        
    }
 
    
    // dragging cancled
    
    func isValidMove(x: Int, y: Int) -> Bool{
        x >= 0 && x < GridSize && y >= 0 && y < GridSize
    }
    
    //TODO move
    func movePiece(_ piece: Piece, to x: Int, y: Int){
        
        if let index = pieces.firstIndex(where: {$0.id == piece.id}){
            
            pieces[index].position.x = x
            pieces[index].position.y = y
            
        }
                
    }
    
    
    //solve
    func Solve(){
        guard let selectedBoard = solutions[selectedView] else {return }

        withAnimation(.spring(response: 3, dampingFraction: 0.75)){
            
            for index in pieces.indices{
                
                let pieceName = pieces[index].outline.name
                guard let solution = selectedBoard[pieceName] else {return}
                
                
                let orientation = Orientation(rawValue: solution.orientation) ?? .up
                pieces[index].position.orientation = orientation
                
                let (expectedx, expectedy) = getCorrectLocation(for: pieces[index], solution: solution)
                
                pieces[index].position.x = expectedx
                pieces[index].position.y = expectedy
            }
        }
    }
    
    //Reset
    func resetGame(){
        withAnimation(.easeIn(duration: 1.25)){
            defaultPosition()
            draggedPentominoPieces = nil
        }
    }
    
    // set opacity
    func opacity(for piece: Piece) -> Double{
        
        if draggedPentominoPieces?.id == piece.id {
            return 0.8
        }
        if correctlyPlacedPiece(piece: piece){
            return 0.6
        }
        return 1.0
    }
    
    
    func rotatePieces(piece: Piece) {
        if let index = pieces.firstIndex(where: {$0.id == piece.id}){
            pieces[index].position.orientation =  pieces[index].position.orientation.Rotated()
        }
    }
    func MirrorPieces(piece: Piece){
        if let index = pieces.firstIndex(where: {$0.id == piece.id}){
            pieces[index].position.orientation =  pieces[index].position.orientation.Mirrored()
        }
    }
    
    func correctlyPlacedPiece(piece: Piece) -> Bool {
        guard selectedView != "FreeBoard" , let solution = solutions[selectedView]?[piece.outline.name] else {return false}
        
        let pieceOrientation = Orientation(rawValue: solution.orientation) ?? .up
       
        let pieceCorrectOrientation =  piece.position.orientation == pieceOrientation
        
        let (expectedx, expectedy) = getCorrectLocation(for: piece, solution: solution)
        
        let x = piece.position.x == expectedx
        let y = piece.position.y == expectedy
        return x && y && pieceCorrectOrientation
    }
    
    
    func getCorrectLocation(for piece: Piece, solution: solutionsPiece ) -> (expectedx: Int, expectedy: Int){
        let pieceName = piece.outline.name
        let orientation = Orientation(rawValue: solution.orientation) ?? .up
        
        var expectedx = solution.x + 2
        var expectedy = solution.y
        
        
        if ["P", "N", "L", "Y"].contains(pieceName) &&
            (orientation == .right ||
             orientation == .left ||
             orientation == .rightMirrored) && ["FourHoles", "FourNotches", "13Holes", "Flower", "OneHole"].contains(selectedView) {
            
            expectedx = solution.x + 3
            expectedy = solution.y - 1
        }
        else {
            expectedx = solution.x + 2
            expectedy = solution.y
            
        }
        if  pieceName == "I" &&
                (orientation == .right ||
                 orientation == .left ||
                 orientation == .rightMirrored ||
                 orientation == .leftMirrored )
                && ["13Holes", "5x12", "OneHole"].contains(selectedView) {
            
            expectedx = solution.x + 4
            expectedy = solution.y - 2
        }
        if  pieceName == "U" &&
                (orientation == .right || orientation == .rightMirrored  )
                && ["Flower", "OneHole"].contains(selectedView) {
            
            expectedx = solution.x + 1
            expectedy = solution.y
        }
        
        
        if ["N", "L", "Y"].contains(pieceName) &&
            (orientation == .right ||
             orientation == .left ||
             orientation == .rightMirrored ||
             orientation == .leftMirrored )
            && ["6x10", "5x12"].contains(selectedView) {
            
            
            expectedx = solution.x + 3
            expectedy = solution.y - 1
        }
        if  pieceName == "U" &&
                (orientation == .left ||
                 orientation == .leftMirrored )
                && selectedView == "6x10" {
            
            expectedx = solution.x + 2
            expectedy = solution.y + 1
        }
        
        return (expectedx, expectedy)
    }
    
}

