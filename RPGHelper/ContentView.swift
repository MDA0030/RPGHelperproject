//
//  ContentView.swift
//
//  Created by matt on 10/26/26.
//
//  Credit mainmenu image to Janos Metropolitan Musuem of Art from Unsplash.com free use license (free use personal and commercial license)
//

import SwiftUI
import Combine

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    Text("Main Menu")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.bottom, 20)
                    
                    NavigationLink(destination: MapView()) {
                        menuButton(title: "Map", icon: "map")
                    }
                    
                    NavigationLink(destination: GoldView()) {
                        menuButton(title: "Gold", icon: "dollarsign.circle")
                    }
                    
                    NavigationLink(destination: StrongholdView()) {
                        menuButton(title: "Stronghold", icon: "shield")
                    }
                    
                    NavigationLink(destination: NPCView()) {
                        menuButton(title: "NPC", icon: "person.2")
                    }
                    
                    NavigationLink(destination: CityNotesView()) {
                        menuButton(title: "City Notes", icon: "building.2")
                    }
                    
                    NavigationLink(destination: MagicItemsView()) {
                        menuButton(title: "Magic Items", icon: "wand.and.stars")
                    }
                    
                    NavigationLink(destination: FavoritesView()) {
                        menuButton(title: "Favorites", icon: "heart.fill")
                    }
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Home")
            .background {
                Color.clear
                    .overlay {
                        Image("mainmenu")
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .opacity(0.9)
                    }
                    .clipped()
                    .ignoresSafeArea()
            }
        }
    }

    //menu button
    func menuButton(title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.title3)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundStyle(.white)
            .background(Color.blue)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ContentView()
        .environmentObject(StoreFavorite())
        .environmentObject(CityNotesStore())
}
