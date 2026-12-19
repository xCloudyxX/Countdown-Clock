//
//  Item.swift
//  Clock Countdown
//
//  Created by Cloudy on 05.04.26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
