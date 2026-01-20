//
//  BackupData.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Model cho backup data (JSON format)
struct BackupData: Codable {
    let transactions: [Transaction]
    let categories: [Category]
    let version: Int
    let createdAt: Date
    
    init(transactions: [Transaction], categories: [Category]) {
        self.transactions = transactions
        self.categories = categories
        self.version = 1
        self.createdAt = Date()
    }
}
