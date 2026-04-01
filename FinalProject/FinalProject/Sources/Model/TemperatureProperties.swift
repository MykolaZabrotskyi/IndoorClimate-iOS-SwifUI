//
//  TemperatureProperties.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 24.11.2025.
//

import SwiftUI

struct TemperatureProperties {
    
    let value: Double

    var color: Color {
        switch value {
        case ..<0: return .blue
        case 0..<15: return .mint
        case 15..<25: return .orange
        default: return .red
        }
    }

    var description: String {
        switch value {
        case ..<0: return "Дуже холодно"
        case 0..<15: return "Холодно"
        case 15..<25: return "Комфортна"
        default: return "Спекотно"
        }
    }
}
