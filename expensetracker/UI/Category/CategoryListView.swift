//
//  CategoryListView.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Presentation view hiển thị danh sách categories
struct CategoryListView: View {
    let categories: [Category]
    let onArchive: (UUID) -> Void
    let onRestore: (UUID) -> Void
    let onTap: (Category) -> Void
    
    var body: some View {
        List {
            ForEach(categories) { category in
                CategoryRow(category: category)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onTap(category)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if category.status == .active {
                            Button("Lưu trữ") {
                                onArchive(category.id)
                            }
                            .tint(.orange)
                        } else {
                            Button("Khôi phục") {
                                onRestore(category.id)
                            }
                            .tint(.green)
                        }
                    }
            }
        }
    }
}

#Preview {
    CategoryListView(
        categories: [
            Category(name: "Ăn uống", icon: "fork.knife", status: .active),
            Category(name: "Di chuyển", icon: "car.fill", status: .active)
        ],
        onArchive: { _ in },
        onRestore: { _ in },
        onTap: { _ in }
    )
}
