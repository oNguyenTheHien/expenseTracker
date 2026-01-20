//
//  CategoryFormView.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Presentation view cho category form (chỉ hiển thị UI)
struct CategoryFormView: View {
    @ObservedObject var config: CategoryFormConfig
    
    var body: some View {
        Form {
            Section("Thông tin danh mục") {
                HStack {
                    TextField("Tên danh mục", text: $config.name)
                    
                    Text("\(config.name.count)/50")
                        .font(.caption)
                        .foregroundColor(config.name.count > 50 ? .red : .secondary)
                }
                
                if let icon = config.icon {
                    HStack {
                        Text("Icon đã chọn")
                        Spacer()
                        Image(systemName: icon)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Section("Chọn icon") {
                IconPickerView(selectedIcon: $config.icon)
                    .frame(height: 300)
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
    CategoryFormView(config: CategoryFormConfig())
}
