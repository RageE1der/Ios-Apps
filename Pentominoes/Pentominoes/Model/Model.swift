//
//  Pentominoes
//  Starter code for model
//  CMPSC475
//
import Foundation


//Mark:- Shapes models
struct Point: Codable {
    let x : Int
    let y : Int
}

struct Size: Codable {
    let width : Int
    let height : Int
}

typealias Outline = [Point]
typealias Outlines = [Outline]

struct PentominoOutline: Codable {
    let name : String
    let size : Size
    let outline : Outline
}

struct PuzzleOutline: Codable {
    let name : String
    let size : Size
    let outlines : Outlines
}


// a Piece is the model data that the view uses to display a pentomino
struct Piece : Identifiable {
    var id: UUID = UUID()
    var position : Position = Position()
    var outline : PentominoOutline
    
}

//Mark:- Pieces Model
// identifies placement of a single pentomino on a board, including x/y coordinate and its rotations.
//Order of rotations matters - X, Y, then Z.  Uses unit coordinates on a 14 x 14 board
struct Position: Hashable  {
    var x : Int = 0
    var y : Int = 0
    //TODO: extend with orientation information
    var orientation: Orientation = .up
}


// This Orientation type is identical to UIImage.Orientation.  We define it to avoid needing UIKit in the model.  See documentation for this type to see what each value means in terms of rotations and flips.
enum Orientation : String {
    case up, left, down, right
    case upMirrored, leftMirrored, downMirrored, rightMirrored
}


extension Orientation{
    var degree: Double {
        switch self{
        case .up:  return 0
        case .right: return 90
        case .down: return 180
        case .left: return 270
        case .upMirrored: return 0
        case .leftMirrored: return 270
        case .downMirrored: return 180
        case .rightMirrored: return 90
            
        }
    }
    
    func Rotated() -> Orientation{
        switch self{
        case .up:  return .right
        case .right: return .down
        case .left: return .up
        case .down: return .left
        case .upMirrored: return .rightMirrored
        case .leftMirrored: return .upMirrored
        case .downMirrored: return .leftMirrored
        case .rightMirrored: return .downMirrored
       // default: return self
        }
    }
    
    func Mirrored() -> Orientation{
        switch self{
        case .up:  return .upMirrored
        case .right: return .rightMirrored
        case .left: return .leftMirrored
        case .down: return .downMirrored
        case .upMirrored: return .up
        case .leftMirrored: return .left
        case .downMirrored: return .down
        case .rightMirrored: return .right
        }
    }
    
    func isMirrored() -> Bool {
        switch self {
        case .upMirrored, .leftMirrored, .downMirrored, .rightMirrored: return true
        default: return false
        }
    }
    
}

struct solutionsPiece : Codable {
    var x : Int = 0
    var y : Int = 0
    //TODO: extend with orientation information
    var orientation: String
}

typealias Solution = [String: [String: solutionsPiece]]
