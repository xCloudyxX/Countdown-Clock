//
//  CountdownItem.swift
//  Clock Countdown
//
//  Created by Cloudy on 05.04.26.
//


import Foundation

struct CountdownItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var targetDate: Date
    var isActive: Bool

    init(id: UUID = UUID(), title: String, targetDate: Date, isActive: Bool = false) {
        self.id = id
        self.title = title
        self.targetDate = targetDate
        self.isActive = isActive
    }

    var remainingTime: TimeInterval {
        max(0, targetDate.timeIntervalSinceNow)
    }

    var isExpired: Bool {
        targetDate.timeIntervalSinceNow <= 0
    }
}