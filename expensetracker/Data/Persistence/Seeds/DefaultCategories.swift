//
//  DefaultCategories.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Danh mục mặc định seed khi khởi tạo app lần đầu
struct DefaultCategories {
    static let defaults: [Category] = [
        Category(
            name: "Ăn uống",
            icon: "fork.knife",
            status: .active
        ),
        Category(
            name: "Di chuyển",
            icon: "car.fill",
            status: .active
        ),
        Category(
            name: "Mua sắm",
            icon: "cart.fill",
            status: .active
        ),
        Category(
            name: "Giải trí",
            icon: "ticket.fill",
            status: .active
        ),
        Category(
            name: "Khác",
            icon: "square.grid.2x2",
            status: .active
        )
    ]
}
