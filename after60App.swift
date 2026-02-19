//
//  after60App.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

@main
struct after60App: App {
    init() {
        // Setup notification actions on app launch
        NotificationManager.shared.setupNotificationActions()
        
        // Request notification permission
        Task {
            _ = await NotificationManager.shared.requestPermission()
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
