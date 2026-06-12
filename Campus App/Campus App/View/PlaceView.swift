//
//  PlaceView.swift
//  Campus App
//
//  Created by Kush Patel on 3/3/26.
//

import SwiftUI


struct PlaceView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    let place: Place
   

    
    var body: some View {
      
        VStack(spacing: 4){
            ZStack{
                Circle()
                    .fill(.white)
                    .frame(width: 50, height: 50)
                    .shadow(color: .gray.opacity(0.2), radius: 4, x: 0, y: 2)
                
                ZStack{
                    
                    
                    Circle()
                        .foregroundStyle(LocationModel.starbuttonMapColor(for: place))
                        .font(.system(size: 25))
                    
                    Image(systemName: LocationModel.changeBuildingIcon(for: place))
                        .foregroundStyle(LocationModel.changeBuildingColor(for: place))
                        .font(.system(size: 25))
                }
                
                
                
            }
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)){
                LocationModel.selectedPlace = place
            }
        }

            
            Text(place.name)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background{
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundStyle(LocationModel.darkblue)
                }
    }
        

}



