//
//  FilterSheet.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Sheet để chọn filter cho Dashboard
struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var filterCriteria: FilterCriteria
    
    let categories: [Category]
    
    @State private var selectedType: TransactionTypeFilter
    @State private var selectedCategoryIds: Set<UUID>
    
    init(filterCriteria: Binding<FilterCriteria>, categories: [Category]) {
        self._filterCriteria = filterCriteria
        self.categories = categories
        self._selectedType = State(initialValue: filterCriteria.wrappedValue.transactionType)
        self._selectedCategoryIds = State(initialValue: Set(filterCriteria.wrappedValue.categoryIds))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Loại giao dịch") {
                    Picker("Loại", selection: $selectedType) {
                        ForEach(TransactionTypeFilter.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Danh mục") {
                    if categories.isEmpty {
                        Text("Không có danh mục")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(categories) { category in
                            Button {
                                if selectedCategoryIds.contains(category.id) {
                                    selectedCategoryIds.remove(category.id)
                                } else {
                                    selectedCategoryIds.insert(category.id)
                                }
                            } label: {
                                HStack {
                                    if let icon = category.icon {
                                        Image(systemName: icon)
                                    }
                                    Text(category.name)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if selectedCategoryIds.contains(category.id) {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Lọc")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Đóng") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Áp dụng") {
                        applyFilter()
                    }
                }
                
                ToolbarItem(placement: .bottomBar) {
                    Button("Xóa filter") {
                        clearFilter()
                    }
                }
            }
        }
    }
    
    private func applyFilter() {
        filterCriteria.transactionType = selectedType
        filterCriteria.categoryIds = Array(selectedCategoryIds)
        dismiss()
    }
    
    private func clearFilter() {
        filterCriteria = FilterCriteria.default
        selectedType = .all
        selectedCategoryIds.removeAll()
        dismiss()
    }
}
