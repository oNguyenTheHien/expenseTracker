//
//  DashboardScreen.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Container view cho Dashboard với tổng quan thu/chi
struct DashboardScreen: View {
    @EnvironmentObject var categoryStore: CategoryStore
    
    @State private var transactions: [Transaction] = []
    @State private var selectedPeriod: Period = .month
    @State private var isLoading = false
    @State private var searchText = ""
    @State private var showFilterSheet = false
    @State private var filterCriteria = FilterCriteria.default
    @State private var showShareSheet = false
    @State private var csvFileURL: URL?
    @State private var isExporting = false
    @State private var exportError: String?
    
    private let transactionRepository = TransactionRepositoryImpl()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Period Picker
                Picker("Khoảng thời gian", selection: $selectedPeriod) {
                    ForEach(Period.allCases, id: \.self) { period in
                        Text(period.displayName).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Summary Cards
                            HStack(spacing: 12) {
                                SummaryCardView(
                                    title: "Tổng thu",
                                    amount: summary.totalIncome,
                                    color: .green
                                )
                                
                                SummaryCardView(
                                    title: "Tổng chi",
                                    amount: summary.totalExpense,
                                    color: .red
                                )
                                
                                SummaryCardView(
                                    title: "Số dư",
                                    amount: summary.balance,
                                    color: summary.balance >= 0 ? .green : .red
                                )
                            }
                            .padding(.horizontal)
                            
                            // Search Bar
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondary)
                                TextField("Tìm kiếm ghi chú...", text: $searchText)
                                
                                if !searchText.isEmpty {
                                    Button {
                                        searchText = ""
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            .padding(.horizontal)
                            
                            // Transaction List
                            if filteredTransactions.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "chart.bar.fill")
                                        .font(.system(size: 60))
                                        .foregroundColor(.secondary)
                                    Text("Không có giao dịch")
                                        .font(.headline)
                                    if filterCriteria != .default || !searchText.isEmpty {
                                        Text("Thử thay đổi bộ lọc")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)
                            } else {
                                VStack(spacing: 0) {
                                    ForEach(filteredTransactions) { transaction in
                                        VStack(spacing: 0) {
                                            TransactionRow(
                                                transaction: transaction,
                                                categoryName: getCategoryName(for: transaction.categoryId)
                                            )
                                            .padding(.horizontal)
                                            .padding(.vertical, 8)
                                            
                                            Divider()
                                        }
                                    }
                                }
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showFilterSheet = true
                        } label: {
                            Label("Lọc", systemImage: "line.3.horizontal.decrease.circle")
                        }
                        
                        Button {
                            exportToCSV()
                        } label: {
                            Label("Xuất CSV", systemImage: "square.and.arrow.up")
                        }
                        .disabled(filteredTransactions.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheet(
                    filterCriteria: $filterCriteria,
                    categories: categoryStore.activeCategories
                )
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
            .task {
                await loadData()
            }
            .refreshable {
                await loadData()
            }
            .onChange(of: selectedPeriod) { _, _ in
                updateFilterDateRange()
            }
            .onChange(of: searchText) { _, newValue in
                filterCriteria.searchText = newValue
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredTransactions: [Transaction] {
        transactions.filter { filterCriteria.matches($0) }
    }
    
    private var summary: DashboardSummary {
        let filtered = filteredTransactions
        let income = filtered
            .filter { $0.type == .income }
            .map(\.amount)
            .reduce(0, +)
        
        let expense = filtered
            .filter { $0.type == .expense }
            .map(\.amount)
            .reduce(0, +)
        
        return DashboardSummary(
            totalIncome: income,
            totalExpense: expense,
            period: selectedPeriod,
            dateRange: selectedPeriod.defaultRange
        )
    }
    
    // MARK: - Methods
    
    private func loadData() async {
        isLoading = true
        await categoryStore.loadCategories()
        
        do {
            transactions = try await transactionRepository.getAll()
            updateFilterDateRange()
            isLoading = false
        } catch {
            print("❌ Failed to load transactions: \(error)")
            isLoading = false
        }
    }
    
    private func updateFilterDateRange() {
        filterCriteria.dateRange = selectedPeriod.defaultRange
    }
    
    private func getCategoryName(for categoryId: UUID) -> String {
        categoryStore.categories.first { $0.id == categoryId }?.name ?? "Không rõ"
    }
    
    private func exportToCSV() {
        isExporting = true
        Task {
            do {
                let fileURL = try await CSVExporter.shared.export(
                    transactions: filteredTransactions,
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
    DashboardScreen()
        .environmentObject(CategoryStore())
}
