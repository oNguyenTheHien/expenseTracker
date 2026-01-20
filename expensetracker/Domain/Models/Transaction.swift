//
//  Transaction.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Domain model cho giao dịch thu/chi
struct Transaction: Identifiable, Codable, Equatable {
    let id: UUID
    var type: TransactionType
    var amount: Decimal
    var date: Date
    var note: String
    var categoryId: UUID
    let createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        type: TransactionType,
        amount: Decimal,
        date: Date,
        note: String = "",
        categoryId: UUID,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.amount = amount
        self.date = date
        self.note = note
        self.categoryId = categoryId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// Màu hiển thị dựa trên loại giao dịch
    var displayColor: String {
        switch type {
        case .income:
            return "green"
        case .expense:
            return "red"
        }
    }
}
