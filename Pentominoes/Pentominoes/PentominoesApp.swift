//
//  PentominoesApp.swift
//  Pentominoes
//
//  Created by Kush Patel on 2/16/26.
//

import SwiftUI

@main
struct PentominoesApp: App {
    @State var manager : GameViewModel = GameViewModel()
    
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(manager)
        }
    }
}
