//
//  ThermometerImage.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 24.11.2025.
//

import SwiftUI

struct ThermometerImage {
    
    let value: Double
    
    var image: String {
        switch value {
        case ..<10:
            return "thermometer.low"
        case 10..<25:
            return "thermometer.medium"
        default:
            return "thermometer.high"
        }
    }
}
