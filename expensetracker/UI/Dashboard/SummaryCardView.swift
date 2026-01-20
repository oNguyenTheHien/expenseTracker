//
//  SummaryCardView.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// Card hiển thị tổng thu/chi/số dư
struct SummaryCardView: View {
    let title: String
    let amount: Decimal
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(formatAmount(amount))
                .font(.title2.bold())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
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
    HStack(spacing: 12) {
        SummaryCardView(title: "Tổng thu", amount: 5000000, color: .green)
        SummaryCardView(title: "Tổng chi", amount: 2000000, color: .red)
        SummaryCardView(title: "Số dư", amount: 3000000, color: .green)
    }
    .padding()
}
