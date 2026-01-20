//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by Hien Nguyen on 20/01/26.
//

import SwiftUI

@main
struct ExpenseTrackerApp: App {
    @StateObject private var categoryStore = CategoryStore()
    
    var body: some Scene {
        WindowGroup {
            TabView {
                DashboardScreen()
                    .tabItem {
                        Label("Dashboard", systemImage: "chart.bar.fill")
                    }
                
                TransactionListScreen()
                    .tabItem {
                        Label("Giao dịch", systemImage: "list.bullet")
                    }
                
                CategoryListScreen()
                    .tabItem {
                        Label("Danh mục", systemImage: "folder.fill")
                    }
            }
            .environmentObject(categoryStore)
        }
    }
}
