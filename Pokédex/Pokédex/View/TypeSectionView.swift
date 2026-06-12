//
//  TypeSectionView.swift
//  Pokédex
//
//  Created by Kush Patel on 3/25/26.
//

import SwiftUI

struct TypeSectionView: View {
    let title: String
    let pokemon: [Pokemon]
    let type: PokemonType?
    let isCaptured: Bool

    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 5){
                if isCaptured {
                    Image("PokemonBall")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                } else if let type = type {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color(pokemonType: type))
                }
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            .padding(.horizontal)
            .padding(.top)
           
           ScrollView(.horizontal, showsIndicators: false) {
               HStack(spacing: 12) {
                   ForEach(pokemon) { pokemon in
                       NavigationLink(destination: PokemonDetailView(pokemon: pokemon)) {
                            CardView(pokemon: pokemon)
                        }
                            .buttonStyle(.plain)
                   }
               }
               .padding(.horizontal)
           }
       }
    }
}

struct CardView: View {
    
    let pokemon: Pokemon
    var body: some View {

        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                AsyncImage(url: URL(string: "http://127.0.0.1:8000/pokemon/\(pokemon.id)/image")) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 75, height: 100)
                } placeholder: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 40))
                        .foregroundStyle(.gray)
                }
                .frame(width: 90, height: 90)
                
                VStack(spacing: 2) {
                    Text(pokemon.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(String(format: "#%03d", pokemon.id))
                        .font(.system(size: 11, weight: .light, design: .monospaced))
                        
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding()
            .frame(width: 130)
            .background(
               LinearGradient(
                   colors: pokemon.types.map { Color(pokemonType: $0) },
                   startPoint: .topLeading,
                   endPoint: .bottomTrailing
               )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            if pokemon.captured {
                Image("PokemonBall")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
            }
        }
    }
}
        
