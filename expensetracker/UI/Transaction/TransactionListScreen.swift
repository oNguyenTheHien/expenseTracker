//
//  TransactionListScreen.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Container view quản lý danh sách transactions
struct TransactionListScreen: View {
    @EnvironmentObject var categoryStore: CategoryStore
    
    @State private var transactions: [Transaction] = []
    @State private var isLoading = false
    @State private var showFormSheet = false
    @State private var selectedTransaction: Transaction?
    @State private var showDeleteAlert = false
    @State private var transactionToDelete: UUID?
    @State private var showShareSheet = false
    @State private var csvFileURL: URL?
    @State private var isExporting = false
    @State private var exportError: String?
    
    private let transactionRepository = TransactionRepositoryImpl()
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                } else if transactions.isEmpty {
                    emptyState
                } else {
                    transactionList
                }
            }
            .navigationTitle("Giao dịch")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        exportToCSV()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(transactions.isEmpty)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        selectedTransaction = nil
                        showFormSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showFormSheet) {
                if let transaction = selectedTransaction {
                    TransactionFormSheet(mode: .edit(transaction))
                } else {
                    TransactionFormSheet(mode: .create)
                }
            }
            .onChange(of: showFormSheet) { _, newValue in
                if !newValue {
                    Task {
                        await loadData()
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = csvFileURL {
                    ShareSheet(activityItems: [url])
                }
            }
            .alert("Lỗi xuất CSV", isPresented: .constant(exportError != nil)) {
                Button("OK") {
                    exportError = nil
                }
            } message: {
                if let error = exportError {
                    Text(error)
                }
            }
            .overlay {
                if isExporting {
                    ZStack {
                        Color.black.opacity(0.3)
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Đang xuất CSV...")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(Color(.systemGray))
                        .cornerRadius(12)
                    }
                }
            }
            .alert("Xóa giao dịch", isPresented: $showDeleteAlert) {
                Button("Hủy", role: .cancel) {
                    transactionToDelete = nil
                }
                Button("Xóa", role: .destructive) {
                    if let id = transactionToDelete {
                        deleteTransaction(id)
                    }
                }
            } message: {
                Text("Bạn có chắc muốn xóa giao dịch này?")
            }
            .task {
                await loadData()
            }
            .refreshable {
                await loadData()
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("Chưa có giao dịch")
                .font(.headline)
            Text("Nhấn + để thêm giao dịch đầu tiên")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private var transactionList: some View {
        List {
            ForEach(transactions) { transaction in
                TransactionRow(
                    transaction: transaction,
                    categoryName: getCategoryName(for: transaction.categoryId)
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedTransaction = transaction
                    showFormSheet = true
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button("Xóa") {
                        transactionToDelete = transaction.id
                        showDeleteAlert = true
                    }
                    .tint(.red)
                }
            }
        }
    }
    
    private func loadData() async {
        isLoading = true
        await categoryStore.loadCategories()
        
        do {
            transactions = try await transactionRepository.getAll()
            isLoading = false
        } catch {
            print("❌ Failed to load transactions: \(error)")
            isLoading = false
        }
    }
    
    private func deleteTransaction(_ id: UUID) {
        Task {
            do {
                try await transactionRepository.delete(id: id)
                await BackupManager.shared.scheduleBackup()
                await loadData()
                transactionToDelete = nil
            } catch {
                print("❌ Delete failed: \(error)")
            }
        }
    }
    
    private func getCategoryName(for categoryId: UUID) -> String {
        categoryStore.categories.first { $0.id == categoryId }?.name ?? "Không rõ"
    }
    
    private func exportToCSV() {
        isExporting = true
        Task {
            do {
                let fileURL = try await CSVExporter.shared.export(
                    transactions: transactions,
                    categories: categoryStore.categories
                )
                csvFileURL = fileURL
                isExporting = false
                showShareSheet = true
            } catch {
                exportError = error.localizedDescription
                isExporting = false
            }
        }
    }
}

#Preview {
    TransactionListScreen()
        .environmentObject(CategoryStore())
}
