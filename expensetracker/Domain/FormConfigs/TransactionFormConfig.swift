//
//  TransactionFormConfig.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Form configuration cho tạo/sửa transaction với validation
final class TransactionFormConfig: ObservableObject {
    @Published var type: TransactionType = .expense
    @Published var amount: String = ""
    @Published var date: Date = Date()
    @Published var note: String = ""
    @Published var selectedCategoryId: UUID?
    @Published var validationErrors: [ValidationError] = []
    
    enum ValidationError: Equatable {
        case amountInvalid
        case amountZero
        case categoryNotSelected
        
        var message: String {
            switch self {
            case .amountInvalid:
                return "Số tiền không hợp lệ"
            case .amountZero:
                return "Số tiền phải lớn hơn 0"
            case .categoryNotSelected:
                return "Vui lòng chọn danh mục"
            }
        }
    }
    
    var isValid: Bool {
        validationErrors.isEmpty
    }
    
    var isFormEnabled: Bool {
        !amount.isEmpty && selectedCategoryId != nil
    }
    
    func validate() {
        validationErrors.removeAll()
        
        guard let amountDecimal = Decimal(string: amount.replacingOccurrences(of: ",", with: "")) else {
            validationErrors.append(.amountInvalid)
            return
        }
        
        if amountDecimal <= 0 {
            validationErrors.append(.amountZero)
        }
        
        if selectedCategoryId == nil {
            validationErrors.append(.categoryNotSelected)
        }
    }
    
    func toTransaction() -> Transaction? {
        guard let categoryId = selectedCategoryId,
              let amountDecimal = Decimal(string: amount.replacingOccurrences(of: ",", with: "")) else {
            return nil
        }
        
        return Transaction(
            type: type,
            amount: amountDecimal,
            date: date,
            note: note,
            categoryId: categoryId
        )
    }
    
    func reset() {
        type = .expense
        amount = ""
        date = Date()
        note = ""
        selectedCategoryId = nil
        validationErrors.removeAll()
    }
    
    func populate(from transaction: Transaction) {
        type = transaction.type
        amount = "\(transaction.amount)"
        date = transaction.date
        note = transaction.note
        selectedCategoryId = transaction.categoryId
        validationErrors.removeAll()
    }
}
