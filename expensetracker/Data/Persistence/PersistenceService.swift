//
//  PersistenceService.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation
import SwiftData

/// Singleton service quản lý SwiftData persistence
@MainActor
final class PersistenceService: ObservableObject {
    static let shared = PersistenceService()
    
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    
    private init() {
        let schema = Schema([
            TransactionEntity.self,
            CategoryEntity.self
        ])
        
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic // iCloud sync nếu user bật
        )
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
            modelContext = ModelContext(modelContainer)
            modelContext.autosaveEnabled = true
            
            // Seed default categories nếu lần đầu khởi chạy
            seedDefaultCategoriesIfNeeded()
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }
    
    // MARK: - Transaction CRUD
    
    func saveTransaction(_ transaction: Transaction) throws {
        let entity = TransactionEntity(from: transaction)
        modelContext.insert(entity)
        try modelContext.save()
    }
    
    func fetchAllTransactions() throws -> [Transaction] {
        let descriptor = FetchDescriptor<TransactionEntity>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.map { $0.toModel() }
    }
    
    func updateTransaction(_ transaction: Transaction) throws {
        let predicate = #Predicate<TransactionEntity> { $0.id == transaction.id }
        var descriptor = FetchDescriptor<TransactionEntity>(predicate: predicate)
        descriptor.fetchLimit = 1
        
        guard let entity = try modelContext.fetch(descriptor).first else {
            throw PersistenceError.entityNotFound
        }
        
        entity.type = transaction.type.rawValue
        entity.amount = transaction.amount
        entity.date = transaction.date
        entity.note = transaction.note
        entity.categoryId = transaction.categoryId
        entity.updatedAt = Date()
        
        try modelContext.save()
    }
    
    func deleteTransaction(id: UUID) throws {
        let predicate = #Predicate<TransactionEntity> { $0.id == id }
        let descriptor = FetchDescriptor<TransactionEntity>(predicate: predicate)
        
        guard let entity = try modelContext.fetch(descriptor).first else {
            throw PersistenceError.entityNotFound
        }
        
        modelContext.delete(entity)
        try modelContext.save()
    }
    
    // MARK: - Category CRUD
    
    func saveCategory(_ category: Category) throws {
        let entity = CategoryEntity(from: category)
        modelContext.insert(entity)
        try modelContext.save()
    }
    
    func fetchAllCategories() throws -> [Category] {
        let descriptor = FetchDescriptor<CategoryEntity>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.map { $0.toModel() }
    }
    
    func updateCategory(_ category: Category) throws {
        let predicate = #Predicate<CategoryEntity> { $0.id == category.id }
        var descriptor = FetchDescriptor<CategoryEntity>(predicate: predicate)
        descriptor.fetchLimit = 1
        
        guard let entity = try modelContext.fetch(descriptor).first else {
            throw PersistenceError.entityNotFound
        }
        
        entity.name = category.name
        entity.icon = category.icon
        entity.status = category.status.rawValue
        entity.updatedAt = Date()
        
        try modelContext.save()
    }
    
    func updateCategoryStatus(id: UUID, status: CategoryStatus) throws {
        let predicate = #Predicate<CategoryEntity> { $0.id == id }
        var descriptor = FetchDescriptor<CategoryEntity>(predicate: predicate)
        descriptor.fetchLimit = 1
        
        guard let entity = try modelContext.fetch(descriptor).first else {
            throw PersistenceError.entityNotFound
        }
        
        entity.status = status.rawValue
        entity.updatedAt = Date()
        
        try modelContext.save()
    }
    
    // MARK: - Utility
    
    func clearAll() throws {
        // Delete all transactions
        let transactionDescriptor = FetchDescriptor<TransactionEntity>()
        let transactions = try modelContext.fetch(transactionDescriptor)
        transactions.forEach { modelContext.delete($0) }
        
        // Delete all categories
        let categoryDescriptor = FetchDescriptor<CategoryEntity>()
        let categories = try modelContext.fetch(categoryDescriptor)
        categories.forEach { modelContext.delete($0) }
        
        try modelContext.save()
    }
    
    // MARK: - Seeds
    
    private func seedDefaultCategoriesIfNeeded() {
        do {
            let categories = try fetchAllCategories()
            if categories.isEmpty {
                for defaultCategory in DefaultCategories.defaults {
                    try saveCategory(defaultCategory)
                }
                print("✅ Seeded \(DefaultCategories.defaults.count) default categories")
            }
        } catch {
            print("⚠️ Failed to seed default categories: \(error)")
        }
    }
}
