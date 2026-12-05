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
                        //button to Map screen
                        menuButton(title: "Map", icon: "map")
                    }
                    
                    NavigationLink(destination: GoldView()) {
                        //button to Gold screen
                        menuButton(title: "Gold", icon: "dollarsign.circle")
                    }
                    
                    NavigationLink(destination: StrongholdView()) {
                        //button to Stronghold screen
                        menuButton(title: "Stronghold", icon: "shield")
                    }
                    
                    NavigationLink(destination: NPCView()) {
                        //button to NPC screen
                        menuButton(title: "NPC", icon: "person.2")
                    }
                    
                    NavigationLink(destination: CityNotesView()) {
                        //button to City Notes screen
                        menuButton(title: "City Notes", icon: "building.2")
                    }
                    
                    NavigationLink(destination: MagicItemsView()) {
                        //button to Magic Items screen
                        menuButton(title: "Magic Items", icon: "wand.and.stars")
                    }
                    
                    NavigationLink(destination: FavoritesView()) {
                        //button to Favorites screen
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
                        //fantasy theme img for backdrop of main screen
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
