//
//  PlaceSheetView.swift
//  Campus App
//
//  Created by Kush Patel on 3/3/26.
//

import SwiftUI

struct PlaceSheetView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel

    let place : Place
    
    
    var currentPlace: Place{
        LocationModel.places.first{$0.id == place.id} ?? place
    }
    
    var body: some View {
        
        VStack{
            HStack{
                Spacer()
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .foregroundStyle(LocationModel.starbuttonMapColor(for: currentPlace))
                    .frame(width: 40, height: 40)
                    .overlay{
                        StartNMapButton(imageName: LocationModel.starButtonName(for: currentPlace), action: { LocationModel.changeStartButtonView(for: place.id) })
                            .foregroundStyle(LocationModel.starbuttonColor(for: currentPlace))
                            .font(.system(size: 25))
                    }
            }
            .padding(.trailing, 20)
            .padding(.top, place.year_constructed != -1 ? 25 : 0)
//            Spacer()
            
            Text(place.name)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .tracking(2)
                .padding(.bottom, 10)
            
            if (place.year_constructed != -1){
                ScrollView(.vertical){
                    SheetView(place: place)
                        .padding(.top, 20)
                }
            }
            else {
                SheetView(place: place)
            }
        }
    }
}

struct SheetView: View {
    
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    
    let place : Place
    
    
    var body: some View {
        VStack{

            makeRoundedRectangels(colorValue: Color.white, heightValue: 225)
                .overlay{
                    if let imageName = LocationModel.buildingImage(for: place){
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 225)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .padding(.horizontal, 20)
                    }
                    else{
                        VStack{
                            Image(systemName: "building.2.fill")
                                .foregroundStyle(LocationModel.darkblue)
                                .font(.system(size: 75))
                                .padding(.horizontal, 20)
                            Text("No Image Available")
                                .font(.system(size: 25, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.gray)
                        }
                    }
                }
                .padding(.bottom, 20)
            
            
            makeRoundedRectangels(colorValue: Color.white, heightValue: place.year_constructed != -1 ? 225 :  150)
                .overlay{
                    VStack(alignment: .leading){
                        BuildingDataView(iconName: "building.columns.fill", text: "Building Code", values: Text(place.opp_bldg_code, format: .number))
                        
                        Divider()
                            .padding(.horizontal, 20)
                        
                        if place.year_constructed != -1 {
                            BuildingDataView(iconName: "calendar", text: "Year Constructed", values: Text(place.year_constructed, format: .number))
                            
                            Divider()
                                .padding(.horizontal, 20)
                            
                        }
                        
                        BuildingDataView(iconName: "location.fill", text: "Coordinates", values: Text("\(place.latitude, format: .number), \(place.longitude, format: .number)"))
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)
            
            makeRoundedRectangels(colorValue: Color.white, heightValue: 150)
                .overlay{
                    VStack{
                        Text("\(Image(systemName: "arrow.trianglehead.turn.up.right.circle.fill")) Choose Transportation")
                        TransportationView()
                    }
                }
                .padding(.bottom, 20)
            
            Button{
                LocationModel.Directions(for: place, LocationModel.transportationType.tansportType)
            } label: {
                makeRoundedRectangels(colorValue: LocationModel.darkblue, heightValue: 65)
                    .overlay{
                        Text("\( Image(systemName: "arrow.trianglehead.turn.up.right.circle.fill")) Get Direction")
                            .font(.system(size: 25, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.white)
                        
                        
                    }
            }

            .alert("Transit Not Available", isPresented: Binding(
                get: {LocationModel.getDirectionError != nil},
                set: {_ in LocationModel.getDirectionError = nil}
                
            )){
                Button("OK", role: .cancel) { }
            } message: {
                Text("Transit directions are not available for this location. Please try walking, driving or cycling instead.")
            }
        
        }
    }
}


struct makeRoundedRectangels: View {
    
    let colorValue: Color
    let heightValue: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .padding(.horizontal, 20)
            .foregroundStyle(colorValue)
            .shadow(color: .gray.opacity(0.4), radius: 4)
            .frame(maxWidth: .infinity)
            .frame(height: heightValue)
    }
}

struct BuildingDataView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    let iconName: String
    let text: String
    let values: Text
    
    var body: some View {
        HStack{
            Image(systemName: iconName)
                .font(.system(size: 25))
                .foregroundStyle(LocationModel.darkblue)
            VStack(alignment: .leading){
                
                Text(text)
                    .foregroundStyle(Color.gray.opacity(0.80))
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                
                values
                    .foregroundStyle(LocationModel.darkblue)
                    .font(.system(size: 20, weight: .regular, design: .rounded))
                
            }
            .padding(.leading, 10)
            
        }
        .padding(.leading, 20)
    }
}

struct TransportationView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    var body: some View {
        @Bindable var manager = self.LocationModel
        
        RoundedRectangle(cornerRadius: 10)
            .padding(.horizontal, 20)
            .foregroundStyle(Color.gray.opacity(0.45))
            .shadow(color: .gray.opacity(0.4), radius: 4)
            .frame(width: 375, height: 75)
            .overlay{
                HStack(alignment: .center, spacing: 30){
                    ForEach(TransportationOption.allCases, id: \.self) { option in
                        VStack(alignment: .center){
                            Image(systemName: option.images)
                                .font(.system(size: 25))
                                .frame(width: 30, height: 30)
                            Text(option.rawValue)
                                .font(.system(size: 18, weight: .regular, design: .rounded))
                        }
                        .foregroundStyle(manager.transportationType == option ? Color.white : Color.black)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundStyle(manager.transportationType == option ? LocationModel.darkblue.opacity(0.75) : Color.clear)
                                .frame(width: 75, height: 75)
                        )
                        .onTapGesture{
                            manager.transportationType = option
                            
                            // need to call function to get the route and go to map screen
                        }
                    }
                }
            }
        
    }
}
