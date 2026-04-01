//
//  HistoryPoint.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 26.11.2025.
//

import SwiftData
import Foundation

@Model
class HistoryPoint {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var temperature: Double
    var humidity: Double

    init(temperature: Double, humidity: Double, timestamp: Date = .now) {
        self.id = UUID()
        self.temperature = temperature
        self.humidity = humidity
        self.timestamp = timestamp
    }
}
