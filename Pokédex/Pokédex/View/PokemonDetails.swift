//
//  PokemonDetails.swift
//  Pokédex
//
//  Created by Kush Patel on 3/25/26.
//

import SwiftUI

struct PokemonDetailView: View {
   
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    
    let pokemon : Pokemon
    
    @State private var isCaptured: Bool = false
    @State private var previousEvolutions: [Pokemon] = []
    @State private var nextEvolutions: [Pokemon] = []
    
    private var evolutionRectangleHeight: CGFloat {
        !previousEvolutions.isEmpty && !nextEvolutions.isEmpty ? 475 : 275
    }
    var body: some View {
        ZStack{
            Color(.gray).opacity(0.10)
                .ignoresSafeArea()
            
            ScrollView{
                VStack{
                    Text(pokemon.name)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 20)
                    
                    RectangleView(heightValue: 300)
                        .overlay{
                            VStack{
                                AsyncImage(url: URL(string: "http://127.0.0.1:8000/pokemon/\(pokemon.id)/image")) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    Image(systemName: "questionmark.circle")
                                        .font(.system(size: 40))
                                        .foregroundStyle(.gray)
                                }
                                
                                Text(pokemon.name)
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(String(format: "#%03d", pokemon.id))
                                    .font(.system(.subheadline, design: .monospaced, weight: .light))
                                    .foregroundStyle(.white.opacity(0.8))
                                    .padding(.bottom, 20)
                            }
                        }
                        .foregroundStyle(
                            LinearGradient(
                                colors: pokemon.types.map { Color(pokemonType: $0) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                        )
                    
                    Button {
                        pokemonCaptured()
                    } label: {
                        HStack(spacing: 8) {
                            Image("PokemonBall")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 22, height: 22)
                            Text(isCaptured ? "Release" : "Capture")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(isCaptured  ? Color.red : Color.green)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isCaptured ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                        )
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    HStack(spacing: 5){
                        ForEach(pokemon.types) { type in
                            capsueView(type: type, opacityValue: 1.0, color: Color.white, fontSize: 20)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    RectangleView(heightValue: 150)
                        .foregroundColor(.white)
                        .overlay{
                            VStack{
                                RectangleTitleView(icon: "chart.bar", title: "Stats")
                                HStack(spacing: 24) {
                                    statView(icon: "ruler", name: "HEIGHT", measurment: (String(format: "%.2f m", pokemon.height)),  color: Color.blue)
                                    Divider().frame(height: 75)
                                    statView(icon: "scalemass", name: "WEIGHT", measurment:  (String(format: "%.2f kg", pokemon.weight)), color: Color.orange)
                                }
                                
                            }
                        }
                        .padding(.top)
                       
                    RectangleView(heightValue: 100)
                        .foregroundColor(.white)
                        .overlay{
                            VStack{
                                RectangleTitleView(icon: "exclamationmark.triangle", title: "Weaknesses")
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 5){
                                        ForEach(pokemon.weaknesses) { type in
                                            capsueView(type: type, opacityValue: 0.2, fontSize: 14)
                                        }
                                    }
                                }
                                .padding(.leading, 40)
                            }
                        }
                        .padding(.top)
                    
                    
                    RectangleView(heightValue: evolutionRectangleHeight)
                        .foregroundColor(.white)
                        .overlay{
                            VStack{
                                RectangleTitleView(icon: "arrow.triangle.branch", title: "Evolutions")
                                if !previousEvolutions.isEmpty{
                                    HStack{
                                        Image(systemName: "arrow.left")
                                        Text("Previous")
                                            .font(.system(size: 13, weight: .medium, design: .rounded))
                                            .foregroundColor(Color.gray)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 40)
                                    .padding(.vertical, 2)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack{
                                            ForEach(previousEvolutions) { evolutionPokemon in
                                                NavigationLink(destination: PokemonDetailView(pokemon: evolutionPokemon)) {
                                                    CardView(pokemon: evolutionPokemon)
                                                 }
                                                     .buttonStyle(.plain)
                                        
                                            }
                                        }
                                    }
                                    .padding(.leading, 40)
                                    
                                }
                                if !nextEvolutions.isEmpty{
                                    HStack{
                                        Image(systemName: "arrow.right")
                                        Text("Next")
                                            .font(.system(size: 13, weight: .medium, design: .rounded))
                                            .foregroundColor(Color.gray)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 40)
                                    .padding(.vertical, 2)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack{
                                            ForEach(nextEvolutions) { evolutionPokemon in
                                                NavigationLink(destination: PokemonDetailView(pokemon: evolutionPokemon)) {
                                                    CardView(pokemon: evolutionPokemon)
                                                 }
                                                     .buttonStyle(.plain)
                                        
                                            }
                                        }
                                    }
                                    .padding(.leading, 40)
                                    
                                }
                                

                            }
                        }
                        .padding(.top)
                    
                }
            }
            .onAppear {
                isCaptured = pokemon.captured
                loadEvolutionPokemons()
            }
            
        }
    }
    
    private func pokemonCaptured() {
        Task {

            do {
                try await networkManager.setCapture(for: pokemon.id, isCaptured: !isCaptured)
                isCaptured.toggle()
                
            } catch {
                print("Failed to toggle captured: \(error)")
            }
        }
    }
    
    private func loadEvolutionPokemons(){
        Task {
            if let pokeomonID = pokemon.prev_evolution {
                previousEvolutions = await getPokemon(pokeomonID: pokeomonID)
            }
            if let pokeomonID = pokemon.next_evolution {
                nextEvolutions = await getPokemon(pokeomonID: pokeomonID)
            }
        }
    }
    
    private func getPokemon(pokeomonID: [Int]) async -> [Pokemon] {
            var result: [Pokemon] = []
            for id in pokeomonID {
                if let pokemonValues = try? await networkManager.getPokemon(id: id) {
                    result.append(pokemonValues)
                }
            }
            return result
        }
    
   
}


struct statView: View {
    let icon: String
    let name: String
    let measurment: String
    let color: Color
    
    var body: some View {
        HStack( spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(color)
            VStack(alignment: .center, spacing: 6) {
                Text(name)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.gray)
                Text(measurment)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

            }
           
        }
        
                
    }
}

struct RectangleView: View {
    let heightValue: CGFloat
    
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .frame(maxWidth: .infinity)
            .frame(height: heightValue)
            .padding(.horizontal, 20)
    }
}

struct RectangleTitleView: View {
    let icon: String
    let title: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
            Text(title)
                .font(.system(size: 25, weight: .bold, design: .rounded))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 40)
    }
}


struct capsueView: View {
    let type: PokemonType
    let opacityValue: Double
    var color: Color? = nil
    let fontSize: CGFloat
    
    private var colorValue: Color {
        color ?? Color(pokemonType: type)
        }
    var body: some View {
        HStack(spacing: 8) {
            HStack{
                Image(systemName: "circle.fill")
                    .font(.system(size: (fontSize / 2)))
                    .foregroundStyle(colorValue)
                Text(type.rawValue)
                   
                    .foregroundStyle(colorValue)
                   
            }
            .font(.system(size: fontSize, weight: .medium, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(Color(pokemonType: type).opacity(opacityValue))
            )
            }
    }
}


