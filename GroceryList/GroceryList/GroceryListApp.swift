// GroceryListApp.swift
// GroceryList — BUS 4006
// Entry point. Human-authored scaffold; store injection refined with AI assistance.

import SwiftUI

@main
struct GroceryListApp: App {
    @State private var store = GroceryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(nil)
        }
    }
}
