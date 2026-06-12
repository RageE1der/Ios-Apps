//
//  ContentView.swift
//  Campus App
//
//  Created by Kush Patel on 3/1/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    
    var body: some View {
        
        @Bindable var manager = self.LocationModel
        
        let mapStyle = ToolbarItem(placement: .topBarTrailing){
            ToolBarMenuPicker(systemImage: "map", options: MapStyleOption.allCases) { option in
                option.rawValue
            } onSelect: { option in
                manager.mapStyleOption = option
            }
        }
        
        let userLocation = ToolbarItem(placement: .topBarTrailing){
            
            Button{
                LocationModel.CenterMap()
            } label: {
                Image(systemName: "location")
                    .foregroundColor(LocationModel.cameraRegionDefault ? .gray : .primary)
            }
            .disabled(LocationModel.cameraRegionDefault)
            
        }
        

        let buildingButton = ToolbarItem(placement: .topBarTrailing){
            NavigationLink{
                BuildingListView()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar{
                        ToolbarItem(placement: .principal) {
                                VStack{
                                    
                                    Text("Buildings")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundColor(.black)
                                        .padding(.top, 25)
                                        
                                    
                                }
                        } 
                    }
                    .toolbarBackground(Color.gray.opacity(0.4), for: .navigationBar)
                    .toolbarBackgroundVisibility(.visible, for: .navigationBar)
                
            } label: {
                Image(systemName: "building.2.fill")
                    .foregroundStyle(Color.blue)
            }
        }
        
        NavigationStack{
            
                DownTownMapView()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        HStack{
                            Text("\(Image(systemName: "mappin.and.ellipse")) Penn State")
                                .foregroundColor(.white)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                
                            
                            Spacer()
                                
                           
                        }
                        
                    }
                    mapStyle
                    userLocation
                    buildingButton
                    
                }
                .toolbarBackground(LocationModel.darkblue, for: .navigationBar)
                .toolbarBackgroundVisibility(.visible, for: .navigationBar)
               
        }
    }
}

fileprivate struct ToolBarMenuPicker<option: Hashable>: View {
    let systemImage: String
    let options: [option]
    let title: (option) -> String
    let onSelect: (option) -> Void
    
    var body: some View {
        Menu{
            ForEach(options, id: \.self){ option in
                Button{
                    onSelect(option)
                } label: {
                    Text(title(option))
                }
            }
        }
        label: {
            Image(systemName: systemImage)
        }
    }
}


#Preview {
    ContentView()
        .environment(MapViewModel())
}

