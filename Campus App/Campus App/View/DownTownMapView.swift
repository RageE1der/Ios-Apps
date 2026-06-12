//
//  DownTownMapView.swift
//  Campus App
//
//  Created by Kush Patel on 3/1/26.
//

import SwiftUI
import MapKit

struct DownTownMapView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
   
    
        var body: some View {
        @Bindable var LocationModel = self.LocationModel
        GeometryReader { geoReader in
            MapReader{ reader in
                Map(position: $LocationModel.cameraRegion){
                    
                    ForEach(LocationModel.routes.filter {$0 != LocationModel.route}, id: \.name){ route in
                        MapPolyline(route.polyline)
                            .stroke( .gray, lineWidth:  8)
                        
                    }
                    
                    if let SelectedRoute = LocationModel.route {
                        MapPolyline(SelectedRoute.polyline)
                            .stroke(.blue, lineWidth: 8)
                    }
                    
                    if let directions = LocationModel.directions,
                       LocationModel.CurrentSelectedStepIndex < directions.count {
                        MapPolyline(directions[LocationModel.CurrentSelectedStepIndex].polyline)
                            .stroke(.green, lineWidth: 8)
                    }
                    
                    UserAnnotation()
                    
                    ForEach(LocationModel.places.filter{LocationModel.isSelected(for: $0)}) {place in
                       
                        Annotation("", coordinate: place.coordinate){
                            PlaceView(place: place)
                                .environment(LocationModel)
                        }
                    }
                    
                }
                
                
            }
           
            .mapStyle(LocationModel.mapStyleOption.mapStyle)
            .onMapCameraChange {context in
                LocationModel.region = context.region
                LocationModel.updateButtonStatus(for: context.region )
                
                
                
                
            }
        }

            
        .sheet(item: $LocationModel.selectedPlace){ place in
            if let _ = LocationModel.directions{
                DirectionDetailsView(place: place)
                    .presentationDetents([.fraction(0.45)])
                    .interactiveDismissDisabled()
                    .presentationBackgroundInteraction(.enabled(upThrough: .fraction(0.45)))
                   
            }
            
            else{
                PlaceSheetView(place: place)
                    .presentationDetents([.fraction(1.0)])
            }
            
        }
        
    }
}
