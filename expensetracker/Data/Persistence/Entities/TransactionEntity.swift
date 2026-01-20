//
//  TransactionEntity.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation
import SwiftData

/// SwiftData entity cho Transaction
@Model
final class TransactionEntity {
    @Attribute(.unique) var id: UUID
    var type: String // "income" hoặc "expense"
    var amount: Decimal
    var date: Date
    var note: String
    var categoryId: UUID
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID,
        type: String,
        amount: Decimal,
        date: Date,
        note: String,
        categoryId: UUID,
        createdAt: Date,
        updatedAt: Date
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
    
    /// Convert từ domain Transaction sang TransactionEntity
    convenience init(from transaction: Transaction) {
        self.init(
            id: transaction.id,
            type: transaction.type.rawValue,
            amount: transaction.amount,
            date: transaction.date,
            note: transaction.note,
            categoryId: transaction.categoryId,
            createdAt: transaction.createdAt,
            updatedAt: transaction.updatedAt
        )
    }
    
    /// Convert từ TransactionEntity sang domain Transaction
    func toModel() -> Transaction {
        Transaction(
            id: id,
            type: TransactionType(rawValue: type) ?? .expense,
            amount: amount,
            date: date,
            note: note,
            categoryId: categoryId,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
