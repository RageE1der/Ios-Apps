//
//  PokemonListView.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

struct PokemonListView: View {
    let pokemon: [Pokemon]
   
    
    var body: some View {
        List{
            ForEach(pokemon) { pokemon in
                    DataView(pokemon: pokemon)
                    .background(
                        NavigationLink("", destination: PokemonDetailView(pokemon: pokemon))
                        .opacity(0)
                        )
                    .listRowBackground(pokemonRowBackground)
                    .listRowSeparator(.hidden)
                    
            }
        }
        .padding(.horizontal, 20)
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
       
    }
    
    private var pokemonRowBackground: some View {
           RoundedRectangle(cornerRadius: 12)
               .fill(Color.white)
               .shadow(color: Color.blue.opacity(0.1), radius: 2, x: 0, y: 1)
               .padding(.vertical, 5)
    }
    

}

struct DataView: View{
    let pokemon: Pokemon
    var body: some View{
        HStack{
            
            RoundedRectangle(cornerRadius: 20)
                .frame(width: 100, height: 100)
                .overlay{
                    
                    AsyncImage(url: URL(string: "http://127.0.0.1:8000/pokemon/\(pokemon.id)/image")) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 40))
                            .foregroundStyle(.gray)
                    }
                }
                .foregroundStyle(
                    LinearGradient(
                        colors: pokemon.types.map { Color(pokemonType: $0) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(alignment: .leading){
                /*@START_MENU_TOKEN@*/Text(pokemon.name)/*@END_MENU_TOKEN@*/
                    .font(.system(size: 28, weight: .bold, design: .rounded))

                HStack(spacing: 8) {
                    ForEach(pokemon.types) { type in
                        HStack{
                            Image(systemName: "circle.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(Color(pokemonType: type))
                            Text(type.rawValue)
                                .foregroundStyle(Color(pokemonType: type))
                               
                        }
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color(pokemonType: type).opacity(0.2))
                        )
                    }
                }
                
                HStack{
                    Image(systemName: "ruler")
                    Text(String(format: "%.2f m", pokemon.height))
                    
                    Image(systemName: "scalemass")
                    Text(String(format: "%.2f kg", pokemon.weight))
                }
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundStyle(Color.gray.opacity(0.85))
            }
            .padding(.leading)
            
            Spacer()
        
            VStack {
                Text(String(format: "#%03d", pokemon.id))
                    .font(.system(.subheadline, design: .monospaced, weight: .light))
                    .foregroundStyle(.gray.opacity(0.5))
                
                if pokemon.captured {
                    Image("PokemonBall")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                } else {
                    Color.clear
                        .frame(width: 36, height: 36)
                }
            }
            .padding(.bottom, 20)
            
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

}

#Preview {
    PokemonListView(pokemon: [Pokemon.standard])
}
