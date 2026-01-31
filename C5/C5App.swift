//
//  C5App.swift
//  C5
//
//  Created by Rizal Khanafi on 12/09/25.
//

import SwiftUI
import CoreData

@main
struct C5App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            LiquidGlass()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
