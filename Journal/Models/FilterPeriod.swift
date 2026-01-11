//
//  FilterPeriod.swift
//  Journal
//
//  Created by Dallin Skinner on 1/10/26.
//

import Foundation

enum FilterPeriod: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case thisYear = "This Year"
    
    var id: String { rawValue }
    
    var dateRange: (start: Date?, end: Date?) {
        let calendar = Calendar.current
        let now = Date()
        
        switch self {
        case .all:
            return (nil, nil)
        case .today:
            let start = calendar.startOfDay(for: now)
            let end = calendar.date(byAdding: .day, value: 1, to: start)
            return (start, end)
        case .thisWeek:
            let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))
            let end = calendar.date(byAdding: .weekOfYear, value: 1, to: start ?? now)
            return (start, end)
        case .thisMonth:
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
            let end = calendar.date(byAdding: .month, value: 1, to: start ?? now)
            return (start, end)
        case .thisYear:
            let start = calendar.date(from: calendar.dateComponents([.year], from: now))
            let end = calendar.date(byAdding: .year, value: 1, to: start ?? now)
            return (start, end)
        }
    }
}
