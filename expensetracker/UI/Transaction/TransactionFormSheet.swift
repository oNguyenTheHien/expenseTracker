//
//  TransactionFormSheet.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Container view quản lý form logic và lưu transaction
struct TransactionFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var categoryStore: CategoryStore
    
    @StateObject private var config = TransactionFormConfig()
    @State private var isSaving = false
    @State private var errorMessage: String?
    
    private let transactionRepository = TransactionRepositoryImpl()
    let mode: FormMode
    
    enum FormMode {
        case create
        case edit(Transaction)
        
        var title: String {
            switch self {
            case .create: return "Thêm giao dịch"
            case .edit: return "Sửa giao dịch"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            TransactionFormView(
                config: config,
                categories: categoryStore.activeCategories
            )
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        saveTransaction()
                    }
                    .disabled(!config.isFormEnabled || isSaving)
                }
            }
            .overlay {
                if isSaving {
                    ProgressView()
                }
            }
            .alert("Lỗi", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .task {
                await categoryStore.loadCategories()
                if case .edit(let transaction) = mode {
                    config.populate(from: transaction)
                }
            }
        }
    }
    
    private func saveTransaction() {
        config.validate()
        
        guard config.isValid else {
            return
        }
        
        guard let transaction = config.toTransaction() else {
            errorMessage = "Dữ liệu không hợp lệ"
            return
        }
        
        isSaving = true
        
        Task {
            do {
                switch mode {
                case .create:
                    try await transactionRepository.create(transaction)
                    
                case .edit(let existingTransaction):
                    let updated = Transaction(
                        id: existingTransaction.id,
                        type: transaction.type,
                        amount: transaction.amount,
                        date: transaction.date,
                        note: transaction.note,
                        categoryId: transaction.categoryId,
                        createdAt: existingTransaction.createdAt,
                        updatedAt: Date()
                    )
                    try await transactionRepository.update(updated)
                }
                
                await BackupManager.shared.scheduleBackup()
                isSaving = false
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                isSaving = false
            }
        }
    }
}

#Preview("Create") {
    TransactionFormSheet(mode: .create)
        .environmentObject(CategoryStore())
}
