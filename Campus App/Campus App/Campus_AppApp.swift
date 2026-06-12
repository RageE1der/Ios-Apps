//
//  Campus_AppApp.swift
//  Campus App
//
//  Created by Kush Patel on 3/1/26.
//

import SwiftUI

@main
struct Campus_AppApp: App {
    @State var manager : MapViewModel = MapViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(manager)
        }
    }
}
