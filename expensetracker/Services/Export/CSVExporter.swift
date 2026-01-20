//
//  CSVExporter.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Service export transactions ra file CSV
actor CSVExporter {
    static let shared = CSVExporter()
    
    private init() {}
    
    /// Export transactions to CSV file
    /// - Returns: URL của file CSV đã tạo
    func export(transactions: [Transaction], categories: [Category]) async throws -> URL {
        guard !transactions.isEmpty else {
            throw CSVExportError.noTransactions
        }
        
        // Generate CSV content
        let csvContent = generateCSV(transactions: transactions, categories: categories)
        
        // Generate filename with timestamp
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        let filename = "ExpenseTracker_\(timestamp).csv"
        
        // Write to temporary directory
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(filename)
        
        do {
            try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            throw CSVExportError.fileWriteFailed(error)
        }
    }
    
    private func generateCSV(transactions: [Transaction], categories: [Category]) -> String {
        var csv = "Date,Type,Category,Amount,Note\n"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        
        for transaction in transactions {
            let date = dateFormatter.string(from: transaction.date)
            let type = transaction.type == .income ? "Income" : "Expense"
            let categoryName = categories.first(where: { $0.id == transaction.categoryId })?.name ?? "Unknown"
            let amount = "\(transaction.amount)"
            let note = escapeCSVField(transaction.note)
            
            csv += "\(date),\(type),\(categoryName),\(amount),\(note)\n"
        }
        
        return csv
    }
    
    private func escapeCSVField(_ field: String) -> String {
        // Escape quotes and wrap in quotes if needed
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return field
    }
}

enum CSVExportError: LocalizedError {
    case noTransactions
    case fileWriteFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .noTransactions:
            return "Không có dữ liệu để xuất"
        case .fileWriteFailed(let error):
            return "Lưu file thất bại: \(error.localizedDescription)"
        }
    }
}
