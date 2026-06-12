//
//  TransportationOption.swift
//  Campus App
//
//  Created by Kush Patel on 3/3/26.
//

import SwiftUI
import MapKit

enum MapStyleOption: String, CaseIterable, Hashable {
    case standard = "Standard"
    case hybrid = "Hybrid"
    case imagery = "Imagery"
    
    var mapStyle: MapStyle{
        switch self{
        case .standard:
            return .standard
        case .hybrid:
            return .hybrid
        case .imagery:
            return .imagery
        }
    }
}


enum TransportationOption: String, CaseIterable, Hashable{
    case walking = "Walking"
    case driving = "Driving"
    case cycling = "Cycling"
    case transit = "Transit"
    
    var tansportType: MKDirectionsTransportType{
        switch self{
        case .walking:
            return .walking
        case .driving:
            return .automobile
        case .cycling:
            return .cycling
        case .transit:
            return .transit
        }
    }
    
    var images: String{
        switch self{
        case .walking:
            return "figure.walk"
        case .driving:
            return "car.fill"
        case .cycling:
            return "bicycle"
        case .transit:
            return "bus.fill"
        }
    }
}

enum ViewScreenOption: String, CaseIterable, Hashable{
    case all = "All"
    case selected = "Selected"
    case favorited = "Favorited"
    
    var ViewScreenType: String{
        switch self{
        case .all:
            return "all"
        case .selected:
            return "selected"
        case .favorited:
            return "favorited"
        }
        
    }
}
