//
//  BackupError.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Errors liên quan đến iCloud backup/restore
enum BackupError: LocalizedError {
    case iCloudUnavailable
    case backupNotFound
    case restoreFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .iCloudUnavailable:
            return "iCloud không khả dụng"
        case .backupNotFound:
            return "Không tìm thấy bản sao lưu"
        case .restoreFailed(let error):
            return "Khôi phục thất bại: \(error.localizedDescription)"
        }
    }
}
