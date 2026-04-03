//
//  FinanceAssignmentApp.swift
//  FinanceAssignment
//
//  Created by Jaydip Gadhiya on 03/04/26.
//

import SwiftUI

@main
struct FinanceAssignmentApp: App {
    let persistence = PersistenceController.shared
    @StateObject private var dataService = DataService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataService)
                .environment(\.managedObjectContext, persistence.context)
        }
    }
}
