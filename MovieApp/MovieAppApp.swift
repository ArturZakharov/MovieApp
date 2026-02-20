//
//  MovieAppApp.swift
//  MovieApp
//
//  Created by Arthur Zakharov on 20/02/2026.
//

import SwiftUI
import CoreData

@main
struct MovieAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
