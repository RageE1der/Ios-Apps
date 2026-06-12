//
//  buildingsModel.swift
//  Campus App
//
//  Created by Kush Patel on 3/1/26.
//


import Foundation
import MapKit

struct Place: Identifiable, Codable, Hashable{
    var id  = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
    var opp_bldg_code: Int
    var year_constructed: Int
    var isSelected: Bool
    var isFavorite: Bool
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.latitude = try container.decode(Double.self, forKey: .latitude)
        self.longitude = try container.decode(Double.self, forKey: .longitude)
        self.opp_bldg_code = try container.decode(Int.self, forKey: .opp_bldg_code)
        self.year_constructed = try container.decodeIfPresent(Int.self, forKey: .year_constructed) ?? -1
        self.isSelected = try container.decodeIfPresent(Bool.self, forKey: .isSelected) ?? false
        self.isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        
    }
    
    init(name: String, latitude: Double = 0.0, longitude: Double = 0.0, opp_bldg_code: Int = 0, year_constructed : Int = 0, isSelected: Bool = false, isFavorite: Bool = false){
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.opp_bldg_code = opp_bldg_code
        self.year_constructed = year_constructed
        self.isSelected = isSelected
        self.isFavorite = isFavorite
    }
    
    init(mapItem: MKMapItem){
        self.name = mapItem.name ?? "Unknown"
        self.latitude = mapItem.location.coordinate.latitude as Double
        self.longitude = mapItem.location.coordinate.longitude as Double
        self.opp_bldg_code = 0
        self.year_constructed = 0
        self.isSelected = false
        self.isFavorite = false
    }
    
    
    var coordinate: CLLocationCoordinate2D{
        CLLocationCoordinate2D(latitude: CLLocationDegrees(latitude), longitude: CLLocationDegrees(longitude))
    }
    
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}

struct CampusCoordinatesData{
    
    static let coordinates = CLLocationCoordinate2D(latitude: 40.79546, longitude: -77.8617)
    
    static let downtownCoordinates = [
        (40.80571, -77.8647),
        (40.79669, -77.87242),
        (40.791831951313,-77.865203974557),
        (40.800364570711,-77.853778542571),
        ].map {(a,b) in CLLocationCoordinate2D(latitude: a, longitude: b)}
        

    static let region = MKCoordinateRegion(center: CampusCoordinatesData.coordinates, span: MKCoordinateSpan(latitudeDelta: 0.0215, longitudeDelta: 0.0215))
        
    
}

