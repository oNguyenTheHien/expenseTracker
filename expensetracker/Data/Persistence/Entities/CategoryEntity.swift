//
//  CategoryEntity.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation
import SwiftData

/// SwiftData entity cho Category
@Model
final class CategoryEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var icon: String?
    var status: String // "active" hoặc "archived"
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID,
        name: String,
        icon: String?,
        status: String,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// Convert từ domain Category sang CategoryEntity
    convenience init(from category: Category) {
        self.init(
            id: category.id,
            name: category.name,
            icon: category.icon,
            status: category.status.rawValue,
            createdAt: category.createdAt,
            updatedAt: category.updatedAt
        )
    }
    
    /// Convert từ CategoryEntity sang domain Category
    func toModel() -> Category {
        Category(
            id: id,
            name: name,
            icon: icon,
            status: CategoryStatus(rawValue: status) ?? .active,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
