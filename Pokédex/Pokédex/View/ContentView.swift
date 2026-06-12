//
//  ContentView.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthManager.self) private var authManager
    
    var body: some View {
        Group {
            if authManager.isAuthenticated{
                TabView {
                    PokedexView()
                        .tabItem {
                            Label("List", systemImage: "list.bullet")
                        }
                    
                    TypesView()
                        .tabItem {
                            Label("Types", systemImage: "square.grid.2x2")
                        }
                    
                    AccountView()
                        .tabItem {
                            Label("Account", systemImage: "person.circle")
                        }
                }
            }
            else{
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthManager())
        .environment(NetworkManager())
}
