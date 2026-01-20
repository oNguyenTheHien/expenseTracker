//
//  DashboardSummary.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Tổng hợp thu/chi cho Dashboard
struct DashboardSummary {
    let totalIncome: Decimal
    let totalExpense: Decimal
    let period: Period
    let dateRange: DateRange
    
    /// Số dư = thu - chi
    var balance: Decimal {
        totalIncome - totalExpense
    }
    
    var balanceColor: String {
        balance >= 0 ? "green" : "red"
    }
}
