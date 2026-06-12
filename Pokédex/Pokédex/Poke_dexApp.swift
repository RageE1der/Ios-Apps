//
//  Poke_dexApp.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

@main
struct Poke_dexApp: App {
    
    @State var authManager = AuthManager()
    @State var networkManager = NetworkManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authManager)
                .environment(networkManager)
                .onAppear{
                    networkManager.configure(with: authManager)
                }
        }
    }
}
