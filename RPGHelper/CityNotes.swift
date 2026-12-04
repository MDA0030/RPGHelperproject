//
//  CityNotes.swift
//  RPGHelper
//  Created by matt on 12/1/26.
//
//  Credit city0 image to Linus Sandvide from Unsplash.com free use license (free use personal and commercial license)
//  Credit images humantown1-7, elf1-2, dw1 and de1-de2 to OpenAI (free use personal and commercial)
//

import Foundation
import SwiftUI
import Combine

let cityArtChoices = [
    "humantown1", "humantown2", "humantown3", "humantown4", "humantown5", "humantown6", "humantown7", "elf1", "elf2", "dw1", "de1", "de2"
]

struct CityParts: Codable, Identifiable {
    var id = UUID()
    var name: String
    var moreNames: [String] = []
    var notes: [String] = []
    var nameOfArt: String = cityArtChoices[0]
}


class CityNotesStore: ObservableObject {
    
    @Published var cities: [CityParts] = [] {
        didSet {
            saveCities()
        }
    }
    
    private let storageKey = "savedCityNotes"
    
    init() {
        loadCities()
    }
    
    private func loadCities() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([CityParts].self, from: data) {
            cities = saved
        }
    }
    
    private func saveCities() {
        if let data = try? JSONEncoder().encode(cities) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    func addCity(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return }
        cities.append(CityParts(name: trimmed))
    }
}

struct CityNotesView : View {
    @EnvironmentObject private var cityStore: CityNotesStore
    @State private var newCityName = ""
    @State private var showAddAlert = false
    
    var body: some View {
        List {
            ForEach($cityStore.cities) {$city in
                NavigationLink(destination: CityDetailView(city: $city)) {
                    HStack {
                        Image(city.nameOfArt)
                            .resizable()
                            .interpolation(.none)
                            .frame(width:40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading) {
                            Text(city.name)
                                .font(.body)
                            Text("\(city.notes.count) notes")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .onDelete {offsets in cityStore.cities.remove(atOffsets: offsets)
            }
        }
        .overlay {
            if cityStore.cities.isEmpty {
                ContentUnavailableView("No Cities",
                                       systemImage: "building.2",
                                       description: Text("Tap + to add city."))
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    newCityName = ""
                    showAddAlert = true} label: {
                        Image(systemName: "plus")
                    }
            }
        }
        .alert("New City", isPresented: $showAddAlert) {
            TextField("City name", text: $newCityName)
            
        Button("Add") {
            cityStore.addCity(name: newCityName)
        }
        Button("Cancel", role: .cancel) { }
    }
        .navigationTitle("City Notes")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background {
            Color.clear
                .overlay {
                    Image("city0")
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .opacity(0.8)
                        }
                .clipped()
                .ignoresSafeArea()
                }
        }
    }
  
struct CityDetailView: View {
    
    @Binding var city: CityParts
    @State private var newNote = ""
    @State private var showNoteAlert = false
    @State private var newOtherName = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("City Name")
                        .font(.title2.bold())
                    TextField("Enter city name", text: $city.name)
                        .textFieldStyle(.roundedBorder)
                }
                .cardStyle()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("More Names")
                        .font(.title2.bold())
                    ForEach(city.moreNames, id: \.self) {moreNames in HStack {
                        Text(moreNames)
                        Spacer()
                        Button {
                            city.moreNames.removeAll(where: {$0 == moreNames })
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                    }
                    }
                    HStack {
                        TextField("Add another name", text: $newOtherName)
                            .textFieldStyle(.roundedBorder)
                        Button("Add") {
                            addCityName()
                        }
                    }
                }
                .cardStyle()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Background Art")
                        .font(.title2.bold())
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(cityArtChoices, id: \.self) {nameOfArt in
                                Image(nameOfArt)
                                    .resizable()
                                    .interpolation(.none)
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8)
                                        .stroke(city.nameOfArt == nameOfArt ? Color.blue : Color.clear, lineWidth: 3))
                                    .onTapGesture {
                                        city.nameOfArt = nameOfArt
                                    }
                            }
                        }
                    }
                }
                .cardStyle()
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Notes")
                            .font(.title2.bold())
                        Spacer()
                        Button {
                            newNote = ""
                            showNoteAlert = true
                        } label: {
                            Label("Notes ", systemImage: "plus.circle.fill")
                                .font(.headline)
                        }
                    }
                    if city.notes.isEmpty {
                        Text("No notes. Tap Notes to add.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(city.notes.indices, id: \.self) {index in
                        HStack(alignment: .top) {
                            Text(city.notes[index])
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                            Button {
                                city.notes.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .cardStyle()
            }
            .padding()
        }
        .background {
            Image(city.nameOfArt)
                .resizable()
                .interpolation(.none)
                .scaledToFill()
                .opacity(0.8)
                .ignoresSafeArea()
        }
        .alert("New Note", isPresented: $showNoteAlert) {
            TextField("Write a note", text: $newNote)
            Button("Add") {
                addCityNote()
            }
            Button("Cancel", role: .cancel) { }
        }
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func addCityNote() {
        let trimmed = newNote.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            return
        }
        city.notes.append(trimmed)
    }
    
    private func addCityName() {
        let trimmed = newOtherName.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || city.moreNames.contains(trimmed) {
            return
        }
        city.moreNames.append(trimmed)
        newOtherName = ""
    }
}
        
        
    extension View {
        func cardStyle() -> some View {
            self
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .background(Color(.systemBackground).opacity(0.8))
        }
    }
    
    #Preview {
        NavigationStack {
            CityNotesView()
        }
        .environmentObject(CityNotesStore())
    }
