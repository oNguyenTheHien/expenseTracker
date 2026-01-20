//
//  BackupManager.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Actor quản lý backup/restore dữ liệu lên iCloud
actor BackupManager {
    static let shared = BackupManager()
    
    private let ubiquityContainer = FileManager.default.url(forUbiquityContainerIdentifier: nil)
    private var backupTask: Task<Void, Never>?
    
    private init() {}
    
    /// Schedule backup với debounce 5 giây
    func scheduleBackup() {
        backupTask?.cancel()
        backupTask = Task {
            try? await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
            await performBackup()
        }
    }
    
    /// Thực hiện backup lên iCloud
    func performBackup() async {
        guard let containerURL = ubiquityContainer else {
            print("⚠️ iCloud không khả dụng")
            return
        }
        
        do {
            let transactions = try await PersistenceService.shared.fetchAllTransactions()
            let categories = try await PersistenceService.shared.fetchAllCategories()
            
            let backup = BackupData(transactions: transactions, categories: categories)
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(backup)
            
            let documentsURL = containerURL.appendingPathComponent("Documents", isDirectory: true)
            try FileManager.default.createDirectory(at: documentsURL, withIntermediateDirectories: true)
            
            let backupURL = documentsURL.appendingPathComponent("backup.json")
            try data.write(to: backupURL, options: .atomic)
            
            print("✅ Backup thành công: \(backupURL.path)")
            print("   - Transactions: \(transactions.count)")
            print("   - Categories: \(categories.count)")
        } catch {
            print("❌ Backup thất bại: \(error)")
        }
    }
    
    /// Khôi phục dữ liệu từ iCloud backup
    func restore() async throws {
        guard let containerURL = ubiquityContainer else {
            throw BackupError.iCloudUnavailable
        }
        
        let backupURL = containerURL.appendingPathComponent("Documents/backup.json")
        
        guard FileManager.default.fileExists(atPath: backupURL.path) else {
            throw BackupError.backupNotFound
        }
        
        do {
            let data = try Data(contentsOf: backupURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let backup = try decoder.decode(BackupData.self, from: data)
            
            // Clear existing data
            try await PersistenceService.shared.clearAll()
            
            // Restore categories first (transactions depend on them)
            for category in backup.categories {
                try await PersistenceService.shared.saveCategory(category)
            }
            
            // Restore transactions
            for transaction in backup.transactions {
                try await PersistenceService.shared.saveTransaction(transaction)
            }
            
            print("✅ Restore thành công")
            print("   - Transactions: \(backup.transactions.count)")
            print("   - Categories: \(backup.categories.count)")
        } catch {
            throw BackupError.restoreFailed(error)
        }
    }
}
