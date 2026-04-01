//
//  EspResponse.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 18.11.2025.
//

import SwiftUI

struct EspResponse {
    
    var temperature: String = "waiting response"
    var humidity: String = "waiting response"
}

enum MqttTopic {
    static let temperature = "esp32/dht/temperature"
    static let humidity    = "esp32/dht/humidity"
    static let comfortOut  = "ios/comfort"
}
