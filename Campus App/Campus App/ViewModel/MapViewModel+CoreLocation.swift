//
//  MapViewModel+CoreLocation.swift
//  Campus App
//
//  Created by Kush Patel on 3/3/26.
//

import MapKit


extension  MapViewModel{
    func locationDidChangeAuthorization(_ manager: CLLocationManager){
        switch manager.authorizationStatus {
            case .notDetermined:
                CllocationManager.requestWhenInUseAuthorization()
            case .authorizedAlways, .authorizedWhenInUse:
                CllocationManager.startUpdatingLocation()
            default:
                CllocationManager.stopUpdatingLocation()
            
        }
    }
}
