//
//  JournalApp.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import SwiftUI
import SwiftData

@main
struct JournalApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Post.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            FeedView(modelContext: sharedModelContainer.mainContext)
                .onAppear {
                    // Setup share extension handler
                    let handler = ShareExtensionHandler(modelContext: sharedModelContainer.mainContext)
                    handler.setupNotificationObserver()
                    handler.processPendingPosts() // Process any pending posts on app launch
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
