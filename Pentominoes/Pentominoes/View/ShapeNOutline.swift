//
//  PentominoShapeOutline.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/21/26.
//

import SwiftUI

struct DrawShape: Shape{
    let outline: Outline
    let outLineWidth: Int
    let outLineHeight: Int
    
    
    func path(in rect: CGRect) -> Path{
        
        var path = Path()
        
        guard let firstpoint = outline.first else {return path}
        
        
        
        let newWidth = rect.width / CGFloat(outLineWidth)
        let newHeight = rect.height / CGFloat(outLineHeight)
        
        path.move(to: CGPoint(x: CGFloat(firstpoint.x) * newWidth, y: CGFloat(firstpoint.y) * newHeight))
        
        
        for points in outline.dropFirst(){
            
            let x = CGFloat(points.x) * newWidth
            let y = CGFloat(points.y) * newHeight
    
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
    }
}

struct ShapeOutline: Shape{
    let outLineWidth: Int
    let outLineHeight: Int
    let cellSize: CGFloat

    func path(in rect: CGRect) -> Path{

        var path = Path()

        let newWidth = cellSize * CGFloat(outLineWidth + 1)
        let newHeight = cellSize *  CGFloat(outLineHeight + 1)

        for i in 0...outLineWidth + 1{
            let x = rect.minX + cellSize * CGFloat(i)
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.minY + newHeight))
        }
        
        for i in 0...outLineHeight + 1{
            let y = rect.minY + cellSize * CGFloat(i)
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.minX + newWidth, y: y))
        }
        return path
    }
}



struct PuzzleShape: Shape{
    let outline: Outlines
    let outLineWidth: Int
    let outLineHeight: Int
    
    func path(in rect: CGRect) -> Path{
        
        var path = Path()
        
        let newWidth = rect.width / CGFloat(outLineWidth)
        let newHeight = rect.height / CGFloat(outLineHeight)

        
        for outLine in outline {

            guard let firstpoint = outLine.first else {continue}
            path.move(to: CGPoint(x: CGFloat(firstpoint.x) * newWidth, y: CGFloat(firstpoint.y) * newHeight))
            
            
            for points in outLine.dropFirst() {
                let x = CGFloat(points.x) * newWidth
                let y = CGFloat(points.y) * newHeight
        
                path.addLine(to: CGPoint(x: x, y: y))

            }
            path.closeSubpath()
        }
        
        return path
    }
}

//struct GridLine: Shape{
//    var gridSize: Int
//    
//    func path(in rect: CGRect) -> Path{
//        var path = Path()
//        
//        let size = CGFloat(gridSize)
//        let CellWidth = rect.width / size
//        let cellHeight =  rect.height / size
//        
//        for i in 0...gridSize{
//            let x = rect.minX + CellWidth * CGFloat(i)
//            path.move(to: CGPoint(x: x, y: rect.minY))
//            path.addLine(to: CGPoint(x: x, y: rect.maxY))
//        }
//        
//        for i in 0...gridSize{
//            let y = rect.minY + cellHeight * CGFloat(i)
//            path.move(to: CGPoint(x: rect.minX, y: y))
//            path.addLine(to: CGPoint(x: rect.maxX, y: y))
//        }
//        
//        return path
//    }
//}
