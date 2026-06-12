//
//  BuildingListView.swift
//  Campus App
//
//  Created by Kush Patel on 3/2/26.
//

import SwiftUI

struct BuildingListView: View {
    @Environment(MapViewModel.self) var LocationModel : MapViewModel
    @Environment(\.dismiss) var dismiss

    @State private var ShowSelectedPlace: Place? = nil
    @State private var searchBarText: String = ""

    
    var SearchFilter:[Place] {
        
        let pickerOption: [Place]
        
        switch LocationModel.ViewScreenType {
        case .all:
            pickerOption = Array(LocationModel.places).sorted{ $0.name < $1.name}
        case .selected:
            pickerOption =  Array(LocationModel.places).filter{LocationModel.isSelected(for: $0)}.sorted{ $0.name < $1.name}
           
        case .favorited:
            pickerOption = Array(LocationModel.places).filter{LocationModel.isFavorite(for: $0)}.sorted{ $0.name < $1.name}
        }
        
        return searchBarText.isEmpty ? pickerOption : pickerOption.filter{$0.name.localizedCaseInsensitiveContains(searchBarText)}
    }


    var body: some View {
        @Bindable var manager = self.LocationModel

        ScrollView(.vertical) {
            VStack{
                HStack{
                    
                    Text("\(Image(systemName: "line.3.horizontal.decrease.circle")) Filter")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding(.trailing, 15)
                    
                    
                    Picker("ViewOption", selection: $manager.ViewScreenType) {
                        ForEach(ViewScreenOption.allCases, id: \.self){ option in
                            Text(option.rawValue).tag(option)
                            
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 20)
               
                if SearchFilter.isEmpty{
                    Text("There is no Buiding \(LocationModel.ViewScreenType.rawValue.lowercased())")
                        .foregroundStyle(.black)
                        .padding(.top, 20)
                        .font(.system(size: 15, design: .rounded))
                }
                else {
                    
                    Text("All Buildings")
                        .padding(.leading, 20)
                        .foregroundStyle(Color.gray.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .font(.system(size: 15, design: .rounded))
                        .padding(.top, 20)
                    
                    ForEach(SearchFilter, id: \.self) { places in
                        makeRoundedRectangels(colorValue: Color.white, heightValue: 75)
                            .overlay{
                                ZStack{
                                    Button{
                                        ShowSelectedPlace = places
                                    } label : {
                                        HStack{
                                            RoundedRectangle(cornerRadius: 8)
                                                .frame(width: 55, height: 55)
                                            // implement logic in viewmodel for selecting the color
                                                .foregroundStyle(LocationModel.changeBuildingBackgroundColor(for: places))
                                                .overlay{
                                                    
                                                    // implement logic in viewmodel for selecting the image
                                                    Image(systemName: LocationModel.changeBuildingIcon(for: places))
                                                        .font(.system(size: 25))
                                                        .foregroundStyle(LocationModel.changeBuildingColor(for: places))
                                                }
                                            Text(places.name)
                                                .foregroundStyle(Color.black)
                                                .padding(.leading, 5)
                                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                                .multilineTextAlignment(.leading)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            Spacer()
                                            
                                            // implement logic in viewmodel for selecting the image and color
                                            HStack{
                                                StartNMapButton(imageName: LocationModel.starButtonName(for: places), action: { LocationModel.changeStartButtonView(for: places.id) })
                                                    .foregroundStyle(LocationModel.starbuttonColor(for: places))
                                                    .font(.system(size: 25))
                                                StartNMapButton(imageName: LocationModel.mapButtonName(for: places), action: { LocationModel.changeMapButtonView(for: places.id) } )
                                                    .foregroundStyle(LocationModel.darkblue)
                                                    .font(.system(size: 25))
                                            }
                                            
                                        }
                                        .padding(.horizontal, 35)
                                    }
                                }
                            }
                            .sheet(item: $ShowSelectedPlace){ place in
                                PlaceSheetView(place: place)
                            }
                    }
                    .padding(.top, 10)
                }
            }
        }
        .searchable(text: $searchBarText, prompt: "Search buildings")
        .onChange(of: LocationModel.SheetNavigationButtonPressed){ oldValue, newValue in
            if (newValue != 0){
                dismiss()
                LocationModel.SheetNavigationButtonPressed = 0
            }
        }
    }
    

}

struct StartNMapButton: View{
    let imageName: String
    let action: () -> Void
    var body: some View {
        Button{
            action()
        } label: {
            Image(systemName: imageName)
        }
        
    }
}




#Preview{
    NavigationStack{
        BuildingListView()
            .environment(MapViewModel())
    }
}
