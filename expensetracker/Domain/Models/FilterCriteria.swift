//
//  FilterCriteria.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Filter cho transactions trong Dashboard
struct FilterCriteria: Equatable {
    var dateRange: DateRange?
    var transactionType: TransactionTypeFilter
    var categoryIds: [UUID]
    var searchText: String
    
    static let `default` = FilterCriteria(
        dateRange: nil,
        transactionType: .all,
        categoryIds: [],
        searchText: ""
    )
    
    /// Kiểm tra transaction có match với filter không
    func matches(_ transaction: Transaction) -> Bool {
        // Check date range
        if let range = dateRange, !range.contains(transaction.date) {
            return false
        }
        
        // Check transaction type
        switch transactionType {
        case .all:
            break
        case .income:
            if transaction.type != .income {
                return false
            }
        case .expense:
            if transaction.type != .expense {
                return false
            }
        }
        
        // Check category
        if !categoryIds.isEmpty && !categoryIds.contains(transaction.categoryId) {
            return false
        }
        
        // Check search text
        if !searchText.isEmpty && !transaction.note.localizedCaseInsensitiveContains(searchText) {
            return false
        }
        
        return true
    }
}

enum TransactionTypeFilter: String, CaseIterable {
    case all = "Tất cả"
    case income = "Chỉ thu"
    case expense = "Chỉ chi"
}
