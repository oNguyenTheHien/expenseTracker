//
//  CategoryRepository.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Protocol định nghĩa operations cho Category persistence
protocol CategoryRepository {
    func create(_ category: Category) async throws
    func getAll() async throws -> [Category]
    func get(id: UUID) async throws -> Category?
    func update(_ category: Category) async throws
    func updateStatus(id: UUID, status: CategoryStatus) async throws
    func isNameDuplicate(_ name: String, excludingId: UUID?) async throws -> Bool
}

/// Implementation của CategoryRepository sử dụng PersistenceService
final class CategoryRepositoryImpl: CategoryRepository {
    private let persistence = PersistenceService.shared
    
    func create(_ category: Category) async throws {
        try await MainActor.run {
            try persistence.saveCategory(category)
        }
    }
    
    func getAll() async throws -> [Category] {
        try await MainActor.run {
            try persistence.fetchAllCategories()
        }
    }
    
    func get(id: UUID) async throws -> Category? {
        let all = try await getAll()
        return all.first { $0.id == id }
    }
    
    func update(_ category: Category) async throws {
        try await MainActor.run {
            try persistence.updateCategory(category)
        }
    }
    
    func updateStatus(id: UUID, status: CategoryStatus) async throws {
        try await MainActor.run {
            try persistence.updateCategoryStatus(id: id, status: status)
        }
    }
    
    func isNameDuplicate(_ name: String, excludingId: UUID?) async throws -> Bool {
        let all = try await getAll()
        let activeCategories = all.filter { $0.status == .active }
        
        return activeCategories.contains { category in
            category.name.lowercased() == name.lowercased() &&
            category.id != excludingId
        }
    }
}
