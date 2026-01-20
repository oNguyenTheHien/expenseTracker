//
//  DateRange.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import Foundation

/// Khoảng thời gian từ start đến end
struct DateRange: Equatable {
    let start: Date
    let end: Date
    
    /// Kiểm tra xem date có nằm trong range không
    func contains(_ date: Date) -> Bool {
        return date >= start && date < end
    }
    
    static func today() -> DateRange {
        Period.day.defaultRange
    }
    
    static func thisWeek() -> DateRange {
        Period.week.defaultRange
    }
    
    static func thisMonth() -> DateRange {
        Period.month.defaultRange
    }
}
