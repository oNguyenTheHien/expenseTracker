//
//  Period.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Khoảng thời gian xem Dashboard: Ngày/Tuần/Tháng
enum Period: String, CaseIterable {
    case day = "Ngày"
    case week = "Tuần"
    case month = "Tháng"
    
    var displayName: String {
        return self.rawValue
    }
    
    /// Trả về DateRange mặc định cho period
    var defaultRange: DateRange {
        let calendar = Calendar.current
        let now = Date()
        
        switch self {
        case .day:
            let startOfDay = calendar.startOfDay(for: now)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            return DateRange(start: startOfDay, end: endOfDay)
            
        case .week:
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            let endOfWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: startOfWeek)!
            return DateRange(start: startOfWeek, end: endOfWeek)
            
        case .month:
            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
            return DateRange(start: startOfMonth, end: endOfMonth)
        }
    }
}
