//
//  MapViewModel.swift
//  Campus App
//
//  Created by Kush Patel on 3/1/26.
//

import Foundation
import SwiftUI
import MapKit

@Observable
class MapViewModel: NSObject, CLLocationManagerDelegate{
    
    var places: [Place] = []
    var route: MKRoute?
    var routes: [MKRoute] = []
    var directions: [MKRoute.Step]?
    var selectedPlace: Place?
    
    var region: MKCoordinateRegion = CampusCoordinatesData.region
    var cameraRegion: MapCameraPosition = .region(CampusCoordinatesData.region)
    var mapStyleOption: MapStyleOption = .standard
    var transportationType: TransportationOption = .walking
    var ViewScreenType: ViewScreenOption = .all
    let darkblue: Color = Color(red: 0, green: 0.188, blue: 0.341)
    let CllocationManager: CLLocationManager
    var cameraRegionDefault: Bool = true
    var getDirectionResult: Bool = false
    var getDirectionError: String? = nil
    var SheetNavigationButtonPressed: Int = 0
    
    var CurrentSelectedStepIndex: Int = 0
    
    let BuildingToImages:[String: String] = [
      "Agricultural Administration": "agadmin",
      "Agricultural Engineering": "ageng",
      "Applied Science": "appliedscience",
      "Armsby": "armsby",
      "Visual Arts": "arts",
      "Atherton Hall": "atherton",
      "Beaver Stadium": "beaver",
      "Biomechanics Teaching Lab": "biomechanics",
      "Borland": "borland",
      "Boucke": "boucke",
      "Brumbaugh Hall": "brumbaugh",
      "Bryce Jordan Center": "brycejordan",
      "Buckhout Lab": "buckhout",
      "Burrowes": "burrowes",
      "Business Building": "businessbuilding",
      "Carnegie": "carnegie",
      "Carpenter": "carpenter",
      "Chambers": "chambers",
      "Chandlee Lab": "chandlee",
      "Eisenhower Chapel": "chapel",
      "Chemistry Building": "chemistry",
      "Computer Building": "computer",
      "Davey": "davey",
      "Deike": "deike",
      "Earth-Engineering Sciences": "earthengineeringsciences",
      "Electrical Engineering West": "eewest",
      "Eisenhower Auditorium": "eisenhower",
      "Eisenhower Parking Deck": "eisenhowerparking",
      "Engineering Unit A": "engunit",
      "Smeal College of Business": "smeal"
    ]
    
    var SaveFileUrl: URL{
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("savePlaces.json")
    }
    
    override init(){
        CllocationManager = CLLocationManager()
        super.init()
        loadPlaces()
        CllocationManager.delegate = self
        CllocationManager.desiredAccuracy = kCLLocationAccuracyBest
        CllocationManager.requestWhenInUseAuthorization()
        UINavigationBar.appearance().isTranslucent = false
        
    }
    
    func loadFromBuildings(){
        let filename = "buildings"
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json")
        else {
            fatalError("Failed to locate \(filename) in bundle.")
        }
        guard let data = try? Data(contentsOf: url)
        else {
            fatalError("Failed to locate \(filename) in bundle.")
            
        }
        let decoder = JSONDecoder()
        do {
            places = try decoder.decode([Place].self, from: data)
        }
        catch {
            fatalError("Failed to locate \(filename) in bundle: \(error)")
        }
        
    }
    
    func loadPlaces(){
        do{
            let decoder = JSONDecoder()
            let data = try Data(contentsOf: SaveFileUrl)
            places = try decoder.decode([Place].self, from: data)
        }
        catch{
            loadFromBuildings()
        }
    }
    

    func savePlacesFile() {
      
        do{
            let data = try JSONEncoder().encode(places)
            try data.write(to: SaveFileUrl)
        }
        catch{
            fatalError("Failed to save: \(error)")
        }
    }
    
    
    func changeStartButtonView(for id: UUID){
        if let index = places.firstIndex(where: {$0.id == id}){
            places[index].isFavorite.toggle()
            savePlacesFile()
        }
        
    }
    
    func changeMapButtonView(for id: UUID){
        if let index = places.firstIndex(where: {$0.id == id}){
            places[index].isSelected.toggle()
            savePlacesFile()
        }
        
    }
    
    // if the building is favoried change image type
    func starButtonName(for place: Place) -> String{
        place.isFavorite  ? "star.fill" : "star"
    }
    
    //if the bulding is favoried change image
    func changeBuildingIcon(for place: Place) -> String{
        place.isFavorite ? "star.fill" : "building.2.fill"
    }
    
    // if the building is selected change image type
    func mapButtonName(for place: Place) -> String {
        place.isSelected ? "map.fill": "map"
    }
    
    // if the building is favorited update the color
    func starbuttonColor(for place: Place) -> Color{
        place.isFavorite ? Color.yellow : Color.gray.opacity(0.75)
    }
    
    // if the building is favorited change the start to yellow
    func changeBuildingColor(for place: Place) -> Color{
        place.isFavorite ? Color.yellow.opacity(0.8) : darkblue.opacity(0.8)
    }
    
    // if the building is favorited and on the map
    func starbuttonMapColor(for place: Place) -> Color{
        place.isFavorite ?  Color.yellow.opacity(0.2) : Color.white
    }
    
    //if the building is favorited change the background color of the box
    func changeBuildingBackgroundColor(for place: Place) -> Color{
        place.isFavorite ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.3)
    }
    
    func isSelected(for place: Place) -> Bool{
        place.isSelected
    }
    
    func isFavorite(for place: Place) -> Bool{
        place.isFavorite
    }

    func CenterMap(){
        withAnimation{
            cameraRegion = .region(CampusCoordinatesData.region)
        }
    }
    
    func updateButtonStatus(for regionCoordiante: MKCoordinateRegion){
        
        let regionCoordianteLatitudeRoundtoFive = (regionCoordiante.center.latitude * 100000).rounded() / 100000
        
        let regionCoordianteLongitudeRoundtoFive = (regionCoordiante.center.longitude * 100000).rounded() / 100000
    
        
        let defaultCoordinates = regionCoordianteLatitudeRoundtoFive == CampusCoordinatesData.region.center.latitude  && regionCoordianteLongitudeRoundtoFive == CampusCoordinatesData.region.center.longitude
        
        
        cameraRegionDefault = defaultCoordinates
    }
    
    func buildingImage(for place: Place) -> String? {
        BuildingToImages[place.name]
    }
    
    func Directions(for place:Place, _ transportType: MKDirectionsTransportType){
        let request = MKDirections.Request()
        request.source = MKMapItem.forCurrentLocation()
        request.destination = MKMapItem(location: place.location, address: nil)
        request.transportType = transportType
        request.requestsAlternateRoutes = true
        
        let directions = MKDirections(request: request)
        directions.calculate { (response, error) in
            if let error = error {
                self.getDirectionError = error.localizedDescription
                return
            }
            if let r = response {
                self.route = r.routes.min(by: {
                    if $0.expectedTravelTime == $1.expectedTravelTime {return $0.distance < $1.distance}
                    return $0.expectedTravelTime < $1.expectedTravelTime
        })
                self.routes = r.routes
                self.directions = r.routes.first?.steps.filter{ !$0.instructions.isEmpty }
                self.getDirectionResult = true
                self.SheetNavigationButtonPressed += 1
                self.selectedPlace = place
            }
        }
    }
    
    func formatTime(time: TimeInterval) -> String{
        let min = Int(time) /  60
        
        if min < 60 {
            return "\(min) min"
        } else {
            let hours = min / 60
            let remainingMinutes = min % 60
            return remainingMinutes == 0 ? "\(hours) hr" : "\(hours) hr \(remainingMinutes) min"
        }
    }
    
    func ArrivalTime(date: Date) -> String{
        let format = DateFormatter()
        format.timeStyle = .short
        return format.string(from: date)
    }
    
    
}















