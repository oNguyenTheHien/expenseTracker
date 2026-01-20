//
//  Category.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Domain model cho danh mục phân loại giao dịch
struct Category: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var icon: String?
    var status: CategoryStatus
    let createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        icon: String? = nil,
        status: CategoryStatus = .active,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
