//
//  CategoryFormSheet.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Container view quản lý form logic và lưu category
struct CategoryFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var categoryStore: CategoryStore
    
    @StateObject private var config = CategoryFormConfig()
    @State private var isSaving = false
    @State private var errorMessage: String?
    
    let mode: FormMode
    
    enum FormMode {
        case create
        case edit(Category)
        
        var title: String {
            switch self {
            case .create: return "Thêm danh mục"
            case .edit: return "Sửa danh mục"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            CategoryFormView(config: config)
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
                            saveCategory()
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
                    if case .edit(let category) = mode {
                        config.populate(from: category)
                    }
                }
        }
    }
    
    private func saveCategory() {
        config.validate(
            againstExisting: categoryStore.categories,
            excludingId: {
                if case .edit(let category) = mode {
                    return category.id
                }
                return nil
            }()
        )
        
        guard config.isValid else {
            return
        }
        
        isSaving = true
        
        Task {
            do {
                switch mode {
                case .create:
                    let category = Category(
                        name: config.name.trimmingCharacters(in: .whitespaces),
                        icon: config.icon,
                        status: .active
                    )
                    try await categoryStore.create(category)
                    
                case .edit(let existingCategory):
                    var updated = existingCategory
                    updated.name = config.name.trimmingCharacters(in: .whitespaces)
                    updated.icon = config.icon
                    updated.updatedAt = Date()
                    try await categoryStore.update(updated)
                }
                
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
    CategoryFormSheet(mode: .create)
        .environmentObject(CategoryStore())
}
