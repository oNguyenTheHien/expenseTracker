//
//  TransactionRepository.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Protocol định nghĩa operations cho Transaction persistence
protocol TransactionRepository {
    func create(_ transaction: Transaction) async throws
    func getAll() async throws -> [Transaction]
    func get(id: UUID) async throws -> Transaction?
    func update(_ transaction: Transaction) async throws
    func delete(id: UUID) async throws
}

/// Implementation của TransactionRepository sử dụng PersistenceService
final class TransactionRepositoryImpl: TransactionRepository {
    private let persistence = PersistenceService.shared
    
    func create(_ transaction: Transaction) async throws {
        try await MainActor.run {
            try persistence.saveTransaction(transaction)
        }
    }
    
    func getAll() async throws -> [Transaction] {
        try await MainActor.run {
            try persistence.fetchAllTransactions()
        }
    }
    
    func get(id: UUID) async throws -> Transaction? {
        let all = try await getAll()
        return all.first { $0.id == id }
    }
    
    func update(_ transaction: Transaction) async throws {
        try await MainActor.run {
            try persistence.updateTransaction(transaction)
        }
    }
    
    func delete(id: UUID) async throws {
        try await MainActor.run {
            try persistence.deleteTransaction(id: id)
        }
    }
}
