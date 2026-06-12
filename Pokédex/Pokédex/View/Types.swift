//
//  Typles.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

    

struct TypesView: View {
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    
    @State private var pokemon: [Pokemon] = []
    
    
    var capturedPokemon: [Pokemon] {
        pokemon.filter{$0.captured}
        
    }
    
    var pokemonCategories: [(type: PokemonType, pokemon: [Pokemon])]{
        var filtered: [(type: PokemonType, pokemon: [Pokemon])] = []
        
        for type in PokemonType.allCases{
            let filteredList =  pokemon.filter{$0.types.contains(type)}
            if !filteredList.isEmpty{
                filtered.append((type: type, pokemon: filteredList))
            }
        }
        
        return filtered
    }
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var searchBarText: String = ""
    @State private var showFiltetList = false
    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack{
                    if !capturedPokemon.isEmpty{
                        TypeSectionView(
                            title: "Captured",
                            pokemon: capturedPokemon,
                            type: nil,
                            isCaptured: true
                        )
                    }
                    ForEach(pokemonCategories, id: \.type) { categorie in
                        TypeSectionView(
                            title: categorie.type.rawValue,
                            pokemon: categorie.pokemon,
                            type: categorie.type,
                            isCaptured: false
                        )
                    }
                    
                }
            }
            .background { backgroundColor }
            .navigationTitle("Types")
            .navigationBarTitleDisplayMode(.large)
            //.toolbarBackground(Color.blue.opacity(0.05), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear { loadPokemon() }
            .refreshable { await loadPokemonAsync() }
            .alert("Error", isPresented: $showError) {
                Button("OK") { showError = false }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
        }
    }
    

    
    private var backgroundColor: some View{
        Color.blue.opacity(0.05)
            .ignoresSafeArea()
    }
    
    private func loadPokemon() {
        Task{
            await loadPokemonAsync()
        }
    }
    private func loadPokemonAsync() async{
        isLoading = true
        defer {isLoading = false}
        
        do {
            pokemon = try await networkManager.getPokemonCollection()
        } catch {
            handleError("Failed to load tasks", error: error)
        }
    }
    
    
    private func handleError(_ message: String, error: Error) {
            if case NetworkManager.NetworkError.unauthorized = error {
                authManager.resetAuthState()
                return
            }
            
            errorMessage = "\(message): \(error.localizedDescription)"
            showError = true
        }

}
