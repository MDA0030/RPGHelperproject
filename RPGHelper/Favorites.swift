//
//  Favorites.swift
//  RPGHelper
//
//  Created by matt on 11/30/26.
//

import SwiftUI
import Combine

//enum for stronghold,npc, or map to be used for favorite
enum FavoriteType: String, Codable, CaseIterable {
    case stronghold = "Stronghold"
    case npc = "NPC"
    case map = "Map"
    
    //symbols matched to stronghold, npc or map
    var icon: String {
        switch self {
        case .stronghold: return "shield"
        case .map: return "map"
        case .npc: return "person.2"
        }
    }
}

//data making up a saved favorite
struct FavoriteData: Codable, Identifiable {
    var id = UUID()
    let faveType: FavoriteType
    let title: String
    let details: [String]
    var imageName: String? = nil
    var mapTiles: [String]? = nil
    var dateSaved = Date()
    //searchbar looks through title, favetype and details
    var textForSearch: String {
        return([title, faveType.rawValue] + details).joined(separator: " ")
    }
}

// class that saves FavoriteData to UserDefauls
class StoreFavorite: ObservableObject {
    @Published var items: [FavoriteData] = []
    private let storageKey = "savedFavoriteItems"
    
    //loads previously saved favorites
    init() {
        loadAFavorite()
    }
    
    // takes new favorite and saves to top of list
    func add(_ item:FavoriteData) {
        items.insert(item, at: 0)
        saveFavorite()
    }

    //returns a favorite if its id is saved
    func isFavorite(id: UUID?) -> Bool {
        guard let id = id else { return false }
        return items.contains(where: { $0.id == id})
    }
    
    //deletes all favorites
    func clearAll() {
        items.removeAll()
        saveFavorite()
    }
    
    //removes a favorite that matches the id
    func remove(id: UUID) {
        items.removeAll(where: { $0.id == id})
        saveFavorite()
    }
    
    //returns favorite if it matches textForSearch
    func filteredItems(faveType: FavoriteType, textForSearch: String) -> [FavoriteData] {
        let ofType = items.filter { $0.faveType == faveType }
        if textForSearch.isEmpty {
            return ofType
        } else {
            return ofType.filter {
                $0.textForSearch.lowercased().contains(textForSearch.lowercased())
            }
        }
    }
    //saves list in UserDefaults
    private func saveFavorite() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    //returns or decodes data to load into UserDefaults
    private func loadAFavorite() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([FavoriteData].self, from: data) {
            items = saved
        }
        
    }
    
}

//struct for button to favorite stronghold, map or NPC selected
struct FavoriteItButton: View {
    let isFavorite: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(isFavorite ? "Saved to Favorites" : "Add to Favorites",
                  systemImage: isFavorite ? "heart.fill" : "heart")
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundStyle(.red)
            .background(Color.red.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

//View for favorites screen, shows saved favorites by section for stronghold, map,NPC with searchbar
struct FavoritesView: View {
    @EnvironmentObject private var favorites:StoreFavorite
    @State private var textForSearch: String = ""
    
    //returns true if nothing found in search or nothing saved
    private var noResult: Bool {
        FavoriteType.allCases.allSatisfy {
            favorites.filteredItems(faveType: $0, textForSearch: textForSearch).isEmpty
        }
    }
    var body: some View {
        List {
            ForEach(FavoriteType.allCases, id: \.self) {
                faveType in let typeItems = favorites.filteredItems(faveType: faveType, textForSearch: textForSearch)
                if !typeItems.isEmpty {
                    Section(faveType.rawValue) {
                        ForEach(typeItems) { item in
                            NavigationLink(destination: FavoriteDetailView(item: item)) {
                                favoriteRow(item)
                            }
                        }
                        .onDelete { offsets in deleteAllItems(typeItems, at: offsets)
                        }
                    }
                    
                }
            }
        }
        .overlay {
            if noResult {
                if favorites.items.isEmpty {
                    ContentUnavailableView("No favorires", systemImage: "heart",
                                           description: Text("Save a map, npc, or stronghold"))
                } else {
                    ContentUnavailableView.search(text: textForSearch)
                }
            }
        }
        .searchable(text: $textForSearch, prompt: "Search Favorites")
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.inline)
    }
    //a single row in list with faveType icon, title and first line of details
    private func favoriteRow(_ item: FavoriteData) -> some View {
        HStack {
            Image(systemName: item.faveType.icon)
                .frame(width: 30)
            VStack(alignment: .leading) {
                Text(item.title)
                    .font(.body)
                if let firstLine = item.details.first {
                    Text(firstLine)
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
            }
        }
        .padding(.vertical, 6)
        }
    //deletes a row selected
    private func deleteAllItems(_ typeItems:[FavoriteData], at offsets: IndexSet) {
        for index in offsets {
            favorites.remove(id: typeItems[index].id)
      }
    }
  }

//View for detailed information of selected favorite
struct FavoriteDetailView: View {
    let item: FavoriteData
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var favorites: StoreFavorite
    
    private let columns = Array(repeating: GridItem(.fixed(32), spacing: 0), count: 10)
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(item.title)
                    .font(.title.bold())
                          
                          //NPC image
                          if let imageName = item.imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 260, maxHeight: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                          //map tiles
                          if let tiles = item.mapTiles {
                        LazyVGrid(columns: columns, spacing: 0) {
                            ForEach(tiles.indices, id: \.self) {index in
                            Image(tiles[index])
                                    .resizable()
                                    .interpolation(.none)
                                    .clipped()
                                    .frame(width: 32, height: 32)
                            }
                        }
                    }
                          //details text
                          VStack(alignment: .leading, spacing: 6) {
                        ForEach(item.details, id: \.self) {
                            line in Text(line)
                        }
                    }
                        .frame(maxWidth: .infinity, alignment: .leading)
                          //remove button
                          Button(role: .destructive) {
                        favorites.remove(id: item.id)
                        dismiss()
                    } label: {
                        Label("Remove", systemImage: "trash")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
            }
            .padding()
        }
        .navigationTitle(item.faveType.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
    
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
    .environmentObject(StoreFavorite())
}

