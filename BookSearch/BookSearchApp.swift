//
//  BookSearchApp.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

@main
struct BookSearchApp: App {

    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(
                    \.managedObjectContext,
                    persistenceController.viewContext
                )
        }
    }
}
