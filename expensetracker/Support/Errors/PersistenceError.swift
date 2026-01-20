//
//  PersistenceError.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Errors liên quan đến persistence operations
enum PersistenceError: LocalizedError {
    case entityNotFound
    case saveFailed(Error)
    case fetchFailed(Error)
    case migrationFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .entityNotFound:
            return "Không tìm thấy dữ liệu"
        case .saveFailed(let error):
            return "Lưu thất bại: \(error.localizedDescription)"
        case .fetchFailed(let error):
            return "Tải dữ liệu thất bại: \(error.localizedDescription)"
        case .migrationFailed(let error):
            return "Migration thất bại: \(error.localizedDescription)"
        }
    }
}
