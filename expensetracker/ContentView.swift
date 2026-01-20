//
//  ContentView.swift
//  ExpenseTracker
//
//  Created by Hien Nguyen on 20/01/26.
//

import SwiftUI

struct ContentView: View {
    @State private var transactions: [Transaction] = []
    @State private var categories: [Category] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let transactionRepository = TransactionRepositoryImpl()
    private let categoryRepository = CategoryRepositoryImpl()
    
    var body: some View {
        NavigationStack {
            List {
                Section("Categories (\(categories.count))") {
                    ForEach(categories) { category in
                        HStack {
                            if let icon = category.icon {
                                Image(systemName: icon)
                                    .foregroundColor(.blue)
                            }
                            Text(category.name)
                            Spacer()
                            Text(category.status.displayName)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section("Transactions (\(transactions.count))") {
                    ForEach(transactions) { transaction in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(transaction.note.isEmpty ? "No note" : transaction.note)
                                    .font(.headline)
                                Text(transaction.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(transaction.type.displayName)
                                    .font(.caption)
                                Text("\(transaction.amount as NSDecimalNumber)")
                                    .foregroundColor(transaction.type == .income ? .green : .red)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Expense Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Test Data") {
                        createTestData()
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Refresh") {
                        loadData()
                    }
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .task {
                loadData()
            }
        }
    }
    
    private func loadData() {
        isLoading = true
        Task {
            do {
                categories = try await categoryRepository.getAll()
                transactions = try await transactionRepository.getAll()
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private func createTestData() {
        Task {
            do {
                let categories = try await categoryRepository.getAll()
                guard let firstCategory = categories.first else {
                    errorMessage = "No categories found"
                    return
                }
                
                let testTransactions = [
                    Transaction(
                        type: .income,
                        amount: 5000000,
                        date: Date(),
                        note: "Lương tháng 12",
                        categoryId: firstCategory.id
                    ),
                    Transaction(
                        type: .expense,
                        amount: 50000,
                        date: Date(),
                        note: "Cà phê sáng",
                        categoryId: firstCategory.id
                    ),
                    Transaction(
                        type: .expense,
                        amount: 150000,
                        date: Date().addingTimeInterval(-86400),
                        note: "Ăn trưa",
                        categoryId: firstCategory.id
                    )
                ]
                
                for transaction in testTransactions {
                    try await transactionRepository.create(transaction)
                }
                
                await BackupManager.shared.scheduleBackup()
                loadData()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    ContentView()
}
