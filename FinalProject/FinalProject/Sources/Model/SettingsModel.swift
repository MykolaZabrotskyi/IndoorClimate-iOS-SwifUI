//
//  SettingsModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 25.11.2025.
//

import SwiftUI

struct SettingsModel: Codable, Equatable {

    enum TemperatureUnit: String, Codable, CaseIterable, Identifiable {
        case celsius
        case fahrenheit
        case kelvin
        
        var id: String { rawValue }
        
        var title: String {
            switch self {
            case .celsius: return "Цельсій"
            case .fahrenheit: return "Фаренгейт"
            case .kelvin: return "Кельвін"
            }
        }
        
        var symbol: String {
            switch self {
            case .celsius: return "°C"
            case .fahrenheit: return "°F"
            case .kelvin: return "K"
            }
        }
    }
    
    var temperatureUnit: TemperatureUnit = .celsius
    
    var location: String = "..."
}
