//
//  TransactionType.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Loại giao dịch: Thu hoặc Chi
enum TransactionType: String, Codable, CaseIterable {
    case income = "income"
    case expense = "expense"
    
    var displayName: String {
        switch self {
        case .income:
            return "Thu"
        case .expense:
            return "Chi"
        }
    }
}
