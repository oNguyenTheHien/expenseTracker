//
//  CategoryStatus.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Trạng thái danh mục: Active (đang dùng) hoặc Archived (đã lưu trữ)
enum CategoryStatus: String, Codable, CaseIterable {
    case active = "active"
    case archived = "archived"
    
    var displayName: String {
        switch self {
        case .active:
            return "Đang dùng"
        case .archived:
            return "Đã lưu trữ"
        }
    }
}
