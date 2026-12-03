//
//  RPGHelperApp.swift
//
//
//  Created by matt on 10/26/26.
//

import SwiftUI
import Combine

@main
struct RPGHelperApp: App {
    @StateObject private var cityNotesStore = CityNotesStore()
    @StateObject private var storeFavorite = StoreFavorite()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(storeFavorite)
                .environmentObject(cityNotesStore)
            
        }
    }
}
