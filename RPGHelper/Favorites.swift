//
//  Favorites.swift
//  RPGHelper
//
//  Created by matt on 11/30/26.
//

import SwiftUI
import Combine

enum FavoriteType: String, Codable, CaseIterable {
    case stronghold = "Stronghold"
    case npc = "NPC"
    case map = "Map"
    
    var icon: String {
        switch self {
        case .stronghold: return "shield"
        case .map: return "map"
        case .npc: return "person.2"
        }
    }
}

struct FavoriteData: Codable, Identifiable {
    var id = UUID()
    let faveType: FavoriteType
    let title: String
    let details: [String]
    var imageName: String? = nil
    var mapTiles: [String]? = nil
    var dateSaved = Date()
    var textForSearch: String {
        return([title, faveType.rawValue] + details).joined(separator: " ")
    }
}

class StoreFavorite: ObservableObject {
    @Published var items: [FavoriteData] = []
    private let storageKey = "savedFavoriteItems"
    
    init() {
        loadAFavorite()
    }
    
    func add(_ item:FavoriteData) {
        items.insert(item, at: 0)
        saveFavorite()
    }

    func isFavorite(id: UUID?) -> Bool {
        guard let id = id else { return false }
        return items.contains(where: { $0.id == id})
    }
    
    func clearAll() {
        items.removeAll()
        saveFavorite()
    }
    
    func remove(id: UUID) {
        items.removeAll(where: { $0.id == id})
        saveFavorite()
    }
    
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
    private func saveFavorite() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    private func loadAFavorite() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([FavoriteData].self, from: data) {
            items = saved
        }
        
    }
    
}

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


struct FavoritesView: View {
    @EnvironmentObject private var favorites:StoreFavorite
    @State private var textForSearch: String = ""
    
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
    private func deleteAllItems(_ typeItems:[FavoriteData], at offsets: IndexSet) {
        for index in offsets {
            favorites.remove(id: typeItems[index].id)
      }
    }
  }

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
                          
                          if let imageName = item.imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 260, maxHeight: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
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
                          VStack(alignment: .leading, spacing: 6) {
                        ForEach(item.details, id: \.self) {
                            line in Text(line)
                        }
                    }
                        .frame(maxWidth: .infinity, alignment: .leading)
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

