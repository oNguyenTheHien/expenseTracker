//
//  TransactionRow.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Reusable row component để hiển thị transaction
struct TransactionRow: View {
    let transaction: Transaction
    let categoryName: String
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.note.isEmpty ? "Không có ghi chú" : transaction.note)
                    .font(.body)
                
                HStack(spacing: 8) {
                    Text(categoryName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(transaction.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(transaction.type.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(formatAmount(transaction.amount))
                    .font(.body.weight(.semibold))
                    .foregroundColor(transaction.type == .income ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatAmount(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
    }
}

#Preview {
    List {
        TransactionRow(
            transaction: Transaction(
                type: .expense,
                amount: 50000,
                date: Date(),
                note: "Cà phê sáng",
                categoryId: UUID()
            ),
            categoryName: "Ăn uống"
        )
        
        TransactionRow(
            transaction: Transaction(
                type: .income,
                amount: 5000000,
                date: Date(),
                note: "Lương tháng 12",
                categoryId: UUID()
            ),
            categoryName: "Thu nhập"
        )
    }
}
