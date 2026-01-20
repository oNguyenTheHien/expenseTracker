//
//  CategoryFormConfig.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Form configuration cho tạo/sửa category với validation
final class CategoryFormConfig: ObservableObject {
    @Published var name: String = ""
    @Published var icon: String? = nil
    @Published var validationErrors: [ValidationError] = []
    
    enum ValidationError: Equatable {
        case nameEmpty
        case nameTooLong
        case nameDuplicate
        
        var message: String {
            switch self {
            case .nameEmpty:
                return "Tên danh mục không được để trống"
            case .nameTooLong:
                return "Tên danh mục tối đa 50 ký tự"
            case .nameDuplicate:
                return "Tên danh mục đã tồn tại"
            }
        }
    }
    
    var isValid: Bool {
        validationErrors.isEmpty
    }
    
    var isFormEnabled: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func validate(againstExisting categories: [Category], excludingId: UUID? = nil) {
        validationErrors.removeAll()
        
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        
        if trimmedName.isEmpty {
            validationErrors.append(.nameEmpty)
        }
        
        if trimmedName.count > 50 {
            validationErrors.append(.nameTooLong)
        }
        
        // Check duplicate (case-insensitive) trong active categories
        let duplicate = categories.contains { category in
            category.name.lowercased() == trimmedName.lowercased() &&
            category.id != excludingId &&
            category.status == .active
        }
        
        if duplicate {
            validationErrors.append(.nameDuplicate)
        }
    }
    
    func reset() {
        name = ""
        icon = nil
        validationErrors.removeAll()
    }
    
    func populate(from category: Category) {
        name = category.name
        icon = category.icon
        validationErrors.removeAll()
    }
}
