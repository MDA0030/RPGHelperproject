//
//  MagicItems.swift
//  RPGHelper
//
//  Created by matt on 12/2/26.
//

import SwiftUI
import SQLite3
import Combine

//struct for magic item, item name, item usable by archtype and item description and id
struct MagicItems: Identifiable {
    let itemId: Int
    let itemName: String
    let itemClass: [String]
    let itemDescript: String
    var id: Int {itemId}
}

//class to read magic item data from MagicItemSQL
class MagicItemsDb: ObservableObject {
    @Published var classNames: [String] = []
    @Published var magicItems: [MagicItems] = []
    private var db: OpaquePointer?
    
    //opens SQL db and reads the items and items archtype
    init() {
        openDb()
        if !tableHasData() {
            runSQL()
        }
        loadItems()
        loadItemArchtype()
    }
    
    //closes the SQL db
    deinit {
        sqlite3_close(db)
    }
    
    //creates sqlite file or opens if already created
    private func openDb() {
        
        guard let folder = try? FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true) else {
            print("Unable to find Database folder")
            return
        }
        let fileURL = folder.appendingPathComponent("magic_items.sqlite")
        if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
            print("Could not open database")
        }
    }
    
    //if the table has data or a row returns true
    private func tableHasData() -> Bool {
        var statement: OpaquePointer?
        let query = "SELECT COUNT(*) FROM magic_items;"
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            return false
        }
        defer { sqlite3_finalize(statement) }
        if sqlite3_step(statement) == SQLITE_ROW {
            return sqlite3_column_int(statement, 0) > 0
        }
        return false
    }
    
    //runs the SQL tables and rows
    private func runSQL() {
        var errorMsg: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, magicItemDbSQL, nil, nil, &errorMsg) != SQLITE_OK {
            if let errorMsg = errorMsg {
                print("Database failed: \(String(cString: errorMsg))")
                sqlite3_free(errorMsg)
            }
        }
    }
    
    //gets the list of archtypes from archgroup SQL table
    private func loadItemArchtype() {
        let query = "SELECT archtype FROM archgroup ORDER BY id;"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            return
        }
        defer { sqlite3_finalize(statement) }
        var loaded: [String] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            loaded.append(columnText(statement, 0))
        }
        classNames = loaded
    }
    
    //gets from SQL all magic item name, charactertier, description ordered by item name
    private func loadItems() {
        let query = """
            SELECT m.id, m.item_name, m.charactertier, IFNULL(d.detailedinfo, '')
            FROM magic_items m
            LEFT JOIN description d ON d.itemid = m.id
            ORDER BY m.item_name;
            """
        
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("Could not find magic items")
            return
        }
        defer { sqlite3_finalize(statement) }
        var loaded: [MagicItems] = []
        //splits text so classes separate
        while sqlite3_step(statement) == SQLITE_ROW {
            let classes = columnText(statement, 2)
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespaces) }
            loaded.append(
                MagicItems(itemId: Int(sqlite3_column_int(statement, 0)), itemName: columnText(statement, 1), itemClass: classes, itemDescript: columnText(statement, 3)))
         }
        magicItems = loaded
    }
    
    //gets column text from row and converts to string
    private func columnText(_ statement: OpaquePointer?, _ index: Int32) -> String {
        guard let cString = sqlite3_column_text(statement, index) else {
            return ""
        }
        return String(cString: cString)
    }
    
    //gets items that match textForSearch or className
    func filteredItems(textForSearch: String, className: String) -> [MagicItems] {
        return magicItems.filter { item in
            let matchesClass = className == "Every Class" || item.itemClass.contains(className)
            let matchesSearch = textForSearch.isEmpty
            || item.itemName.lowercased().contains(textForSearch.lowercased())
            || item.itemDescript.lowercased().contains(textForSearch.lowercased())
            || item.itemClass.contains { $0.lowercased().contains(textForSearch.lowercased()) }
            return matchesClass && matchesSearch
            }
        }
}
    
    //struct for View for MagicItems screen showing items and searchbar
    struct MagicItemsView: View {
        @State private var selectedClass = "Every Class"
        @State private var textForSearch = ""
        @StateObject private var database = MagicItemsDb()
        
        var body: some View {
            List {
                ForEach(database.filteredItems(textForSearch: textForSearch, className: selectedClass)) {item in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.itemName)
                            .font(.headline)
                        Text(item.itemDescript)
                            .font(.subheadline)
                        Text(classSummary(item))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
            }
        }
            .overlay {
                if database.filteredItems(textForSearch: textForSearch, className: selectedClass).isEmpty {
                    ContentUnavailableView.search(text: textForSearch)
                }
            }
            .searchable(text: $textForSearch,prompt: "Search the Magic Items")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Class", selection: $selectedClass) {
                            Text("Every Class").tag("Every Class")
                            ForEach(database.classNames, id: \.self) {className in
                                Text(className).tag(className) }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .navigationTitle("Magic Items")
            .navigationBarTitleDisplayMode(.inline)
    }
        
        //func to return data on what items are usable by an archtype or class
        private func classSummary(_ item: MagicItems) -> String {
            if item.itemClass.count >= database.classNames.count {
                return "Usable by: Every class"
            }
            return "Usable by: " + item.itemClass.joined(separator: ",")
        }
}




#Preview {
    NavigationStack {
        MagicItemsView()
    }
}
