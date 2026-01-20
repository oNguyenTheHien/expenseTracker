//
//  CategoryListScreen.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Container view quản lý logic và state của category list
struct CategoryListScreen: View {
    @EnvironmentObject var categoryStore: CategoryStore
    
    @State private var selectedTab = 0
    @State private var showFormSheet = false
    @State private var selectedCategory: Category?
    @State private var showArchiveAlert = false
    @State private var categoryToArchive: UUID?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $selectedTab) {
                    Text("Đang dùng").tag(0)
                    Text("Đã lưu trữ").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()
                
                if selectedTab == 0 {
                    if categoryStore.activeCategories.isEmpty {
                        emptyState
                    } else {
                        CategoryListView(
                            categories: categoryStore.activeCategories,
                            onArchive: { id in
                                categoryToArchive = id
                                showArchiveAlert = true
                            },
                            onRestore: { _ in },
                            onTap: { category in
                                selectedCategory = category
                                showFormSheet = true
                            }
                        )
                    }
                } else {
                    if categoryStore.archivedCategories.isEmpty {
                        emptyStateArchived
                    } else {
                        CategoryListView(
                            categories: categoryStore.archivedCategories,
                            onArchive: { _ in },
                            onRestore: { id in
                                restoreCategory(id)
                            },
                            onTap: { category in
                                selectedCategory = category
                                showFormSheet = true
                            }
                        )
                    }
                }
            }
            .navigationTitle("Danh mục")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if selectedTab == 0 {
                        Button {
                            selectedCategory = nil
                            showFormSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showFormSheet) {
                if let category = selectedCategory {
                    CategoryFormSheet(mode: .edit(category))
                } else {
                    CategoryFormSheet(mode: .create)
                }
            }
            .onChange(of: showFormSheet) { _, newValue in
                if !newValue {
                    Task {
                        await categoryStore.loadCategories()
                    }
                }
            }
            .alert("Lưu trữ danh mục", isPresented: $showArchiveAlert) {
                Button("Hủy", role: .cancel) {
                    categoryToArchive = nil
                }
                Button("Lưu trữ", role: .destructive) {
                    if let id = categoryToArchive {
                        archiveCategory(id)
                    }
                }
            } message: {
                Text("Danh mục sẽ không hiển thị khi tạo giao dịch mới, nhưng vẫn giữ trong các giao dịch cũ.")
            }
            .task {
                await categoryStore.loadCategories()
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("Chưa có danh mục")
                .font(.headline)
            Text("Nhấn + để thêm danh mục đầu tiên")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateArchived: some View {
        VStack(spacing: 16) {
            Image(systemName: "archivebox")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("Chưa có danh mục đã lưu trữ")
                .font(.headline)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func archiveCategory(_ id: UUID) {
        Task {
            do {
                try await categoryStore.archive(id: id)
                categoryToArchive = nil
            } catch {
                print("❌ Archive failed: \(error)")
            }
        }
    }
    
    private func restoreCategory(_ id: UUID) {
        Task {
            do {
                try await categoryStore.restore(id: id)
            } catch {
                print("❌ Restore failed: \(error)")
            }
        }
    }
}

#Preview {
    CategoryListScreen()
        .environmentObject(CategoryStore())
}
