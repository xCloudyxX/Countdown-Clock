//
//  TimerPreset.swift
//  Clock Countdown
//
//  Created by Cloudy on 05.04.26.
//


import Foundation

struct TimerPreset: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let seconds: Int
}