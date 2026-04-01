//
//  HumidityProperties.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 24.11.2025.
//

import SwiftUI

struct HumidityProperties {
    
    let value: Double

    var description: String {
        switch value {
        case ..<30:
            return "Дуже сухо"
        case 30..<60:
            return "Оптимальна вологість"
        case 60..<80:
            return "Підвищена вологість"
        default:
            return "Дуже висока вологість"
        }
    }
}
