//
//  Shapes.swift
//  Lion Spell
//
//  Created by Kush Patel on 2/4/26.
//

import SwiftUI


struct PentagonShape: Shape {
    let sides: Int
    
    func path(in rect: CGRect) -> Path{
        var path = Path()
        
        
        let lengthx = Double(rect.width / 2)
        let lengthy = Double(rect.height / 2)
        let angle = 360.0 / Double(sides)
        let startingpoint = CGPoint(x: rect.midX , y: rect.midY)
        let currentAngle: Double = 270
        
        
        for side in 0...sides{
            let radians = (currentAngle + (angle * Double(side))) * .pi / 180
            let nextPoint = CGPoint(
                x: startingpoint.x + lengthx * cos(radians),
                y: startingpoint.y + lengthy * sin(radians))
           
            
            if side == 0 {
                path.move(to: nextPoint)
            }
            else{
                path.addLine(to: nextPoint)
             
            }
            
        }
        path.closeSubpath()
        return path
        
    }
}



//#Preview {
//    VStack(spacing: 50){
//        
//        PentagonShape(sides: 5)
//            .fill(Color.blue)
//            .border(Color.red)
//            .frame(width: 200, height: 200)
//           
//            
//        
//    }
//    
//
//}

