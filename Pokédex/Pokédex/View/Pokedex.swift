//
//  Pokedex.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

struct PokedexView: View {
    
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    
    @State private var pokemon: [Pokemon] = []
    @State private var selectedType: Set<PokemonType> = []
    @State private var showCaptured: Bool = false
    
    var pokemonFilter: [Pokemon] {
        var filterPokemon = pokemon
        
        
        if !searchBarText.isEmpty {
            filterPokemon =  filterPokemon.filter { $0.name.localizedStandardContains(searchBarText) }
        }
        
        if !selectedType.isEmpty{
            filterPokemon = filterPokemon.filter{pokemon in
                pokemon.types.contains{selectedType.contains($0)}
            }
        }
        if showCaptured{
            filterPokemon = filterPokemon.filter{$0.captured}
        }
        
        return filterPokemon
    }
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var searchBarText: String = ""
    @State private var showFiltetList = false
    
    var body: some View {
        
        NavigationStack {
            Group {
                if isLoading && pokemon.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView("Loading Pokemon...")
                            .scaleEffect(1.5)
                            .tint(Color(.blue).opacity(0.5))
                            .font(.headline)
                    }
                    
                } else {
                    
                    PokemonListView(pokemon: pokemonFilter)
                        .searchable(text: $searchBarText, placement: .navigationBarDrawer, prompt: "Search Pokédex")
                        .toolbar{
                            ToolbarItem(placement: .topBarTrailing){
                                Menu{
                                    Button("Clear All"){
                                        selectedType = []
                                        showCaptured = false
                                    }
                                    Divider()
                                    Button {
                                            showCaptured.toggle()
                                        } label: {
                                            HStack {
                                                Text("Captured")
                                                if showCaptured {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    Divider()
                                    ForEach(PokemonType.allCases) { type in
                                        Button {
                                            if selectedType.contains(type) {
                                                selectedType.remove(type)
                                            } else {
                                                selectedType.insert(type)
                                            }
                                        } label: {
                                            HStack {
                                                Text(type.rawValue)
                                                if selectedType.contains(type) {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    Image(systemName: "line.3.horizontal.circle")
                                    
                                }
                                }
                            }

                    
                            
                        }
                }
                .background { backgroundColor }
                .navigationTitle("Pokédex")
                .navigationBarTitleDisplayMode(.large)
                //.toolbarBackground(Color.blue.opacity(0.05), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .onAppear {loadPokemon()}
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
            // Check if error is unauthorized
            if case NetworkManager.NetworkError.unauthorized = error {
                //TODO: uncomment for logout
                authManager.resetAuthState()
                return
            }
            
            errorMessage = "\(message): \(error.localizedDescription)"
            showError = true
        }

}

    
#Preview {
    PokedexView()
        .environment(AuthManager())
        .environment(NetworkManager())
}




