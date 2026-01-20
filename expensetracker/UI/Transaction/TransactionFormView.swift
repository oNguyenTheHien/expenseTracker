//
//  TransactionFormView.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Presentation view cho transaction form
struct TransactionFormView: View {
    @ObservedObject var config: TransactionFormConfig
    let categories: [Category]
    
    var body: some View {
        Form {
            Section("Loại giao dịch") {
                Picker("", selection: $config.type) {
                    ForEach(TransactionType.allCases, id: \.self) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            Section("Số tiền") {
                TextField("0", text: $config.amount)
                    .keyboardType(.decimalPad)
                    .font(.title2)
            }
            
            Section("Ngày") {
                DatePicker("Ngày giao dịch", selection: $config.date, displayedComponents: .date)
            }
            
            Section("Danh mục") {
                Picker("Chọn danh mục", selection: $config.selectedCategoryId) {
                    Text("Chọn danh mục").tag(nil as UUID?)
                    ForEach(categories) { category in
                        HStack {
                            if let icon = category.icon {
                                Image(systemName: icon)
                            }
                            Text(category.name)
                        }
                        .tag(category.id as UUID?)
                    }
                }
            }
            
            Section("Ghi chú") {
                TextField("Ghi chú (tùy chọn)", text: $config.note)
            }
            
            if !config.validationErrors.isEmpty {
                Section {
                    ForEach(config.validationErrors, id: \.self) { error in
                        Text(error.message)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
        }
    }
}

#Preview {
    TransactionFormView(
        config: TransactionFormConfig(),
        categories: [
            Category(name: "Ăn uống", icon: "fork.knife"),
            Category(name: "Di chuyển", icon: "car.fill")
        ]
    )
}
