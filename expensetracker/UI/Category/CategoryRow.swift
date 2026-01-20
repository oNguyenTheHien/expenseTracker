//
//  CategoryRow.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Reusable row component để hiển thị category
struct CategoryRow: View {
    let category: Category
    
    var body: some View {
        HStack(spacing: 12) {
            if let icon = category.icon {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.blue)
                    .frame(width: 32)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.body)
                
                if category.status == .archived {
                    Text("Đã lưu trữ")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        CategoryRow(category: Category(name: "Ăn uống", icon: "fork.knife", status: .active))
        CategoryRow(category: Category(name: "Di chuyển", icon: "car.fill", status: .archived))
    }
}
