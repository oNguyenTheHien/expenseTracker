//
//  CategoryStore.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Aggregate Model quản lý state của categories (source of truth)
@MainActor
final class CategoryStore: ObservableObject {
    @Published var categories: [Category] = []
    
    private let repository: CategoryRepository
    
    init(repository: CategoryRepository = CategoryRepositoryImpl()) {
        self.repository = repository
    }
    
    // MARK: - Computed Properties
    
    var activeCategories: [Category] {
        categories.filter { $0.status == .active }
    }
    
    var archivedCategories: [Category] {
        categories.filter { $0.status == .archived }
    }
    
    // MARK: - Operations
    
    func loadCategories() async {
        do {
            categories = try await repository.getAll()
        } catch {
            print("❌ Failed to load categories: \(error)")
        }
    }
    
    func create(_ category: Category) async throws {
        try await repository.create(category)
        await loadCategories()
        await BackupManager.shared.scheduleBackup()
    }
    
    func update(_ category: Category) async throws {
        try await repository.update(category)
        await loadCategories()
        await BackupManager.shared.scheduleBackup()
    }
    
    func archive(id: UUID) async throws {
        try await repository.updateStatus(id: id, status: .archived)
        await loadCategories()
        await BackupManager.shared.scheduleBackup()
    }
    
    func restore(id: UUID) async throws {
        try await repository.updateStatus(id: id, status: .active)
        await loadCategories()
        await BackupManager.shared.scheduleBackup()
    }
    
    func isNameDuplicate(_ name: String, excludingId: UUID? = nil) async throws -> Bool {
        try await repository.isNameDuplicate(name, excludingId: excludingId)
    }
}
