//
//  SheetDeailView.swift
//  Campus App
//
//  Created by Kush Patel on 3/3/26.
//

import SwiftUI
import MapKit

struct DirectionDetailsView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    
    let place: Place
    
    var sortRoutes: [MKRoute]{
        LocationModel.routes.sorted {
            if $0.expectedTravelTime == $1.expectedTravelTime {
                return $0.distance > $1.distance
            }
            return $0.expectedTravelTime < $1.expectedTravelTime}
    }
    

    
    var body: some View {
        @Bindable var manager = self.LocationModel
        
        if let directions = LocationModel.directions{
            VStack{
                
                VStack{
                    HStack{
                        Text("Trip Directions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.blue)
                        
                        Spacer()
                        
                        Button("Cancel Trip", role: .destructive) {
                            LocationModel.selectedPlace = place
                            LocationModel.directions = nil
                            LocationModel.route = nil
                            LocationModel.routes = []
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    ScrollView(.horizontal , showsIndicators: false){
                        HStack{
                            ForEach(sortRoutes.enumerated(), id:\.offset){ index, route in
                                let isSelected = route == LocationModel.route
                
                                Button{
                                    LocationModel.route = route
                                } label: {
                                    
                                    NavigationSelectionView(isSelected: isSelected, index: index, routeETA: route.expectedTravelTime)
                        
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                }
                
                Divider()
                TabView(selection: $manager.CurrentSelectedStepIndex){
                    ForEach(directions.indices, id: \.self){ index in
                        Text(directions[index].instructions)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page)
                .onChange(of: LocationModel.route){ oldRoute , newRoute in
                    LocationModel.CurrentSelectedStepIndex = 0
                    DispatchQueue.main.async {
                        LocationModel.directions = newRoute?.steps.filter { !$0.instructions.isEmpty }
                    }
                }
                
            }
                
            
        }
    }
}
    
    
struct NavigationSelectionView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    let isSelected: Bool
    let index: Int
    let routeETA: TimeInterval
    
    
    var body: some View {
        HStack{
            VStack{
                Circle()
                    .fill(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 44, height: 44)
                    .overlay{
                        Text("\(index + 1)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(isSelected ? .white : .primary)
                            .padding(10)
                            .background(isSelected ? Color(red: 0.1, green: 0.2, blue: 0.5) :Color.gray.opacity(0.2))
                            .clipShape(Circle())
                        
                    }
            }
            VStack(alignment: .leading, spacing: 5){
                HStack(spacing: 6){
                    Image(systemName: "hourglass")
                        .padding(.horizontal, 10)
                    Text(LocationModel.formatTime(time: routeETA))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                
                
                HStack(spacing: 6){
                    Image(systemName: "clock")
                        .padding(.horizontal, 10)
                    Text(LocationModel.ArrivalTime(date: Date().addingTimeInterval(routeETA)))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
            }
            .frame(width: 180, alignment: .leading)
            
            if isSelected{
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.blue)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding()
        .frame(width: 350, height: 100)
        .background{
            RoundedRectangle(cornerRadius: 20)
                .fill(isSelected ? Color.blue.opacity(0.2) :Color.gray.opacity(0.2))
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
               
        }
            
    }
}




