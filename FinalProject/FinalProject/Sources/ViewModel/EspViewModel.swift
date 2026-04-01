//
//  EspViewModel.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 18.11.2025.
//

import SwiftUI
import Combine

class EspViewModel: ObservableObject {
    
    @Published var lastTemperature: Double = 0
    @Published var lastHumidity: Double = 0

    var historyViewModel: HistoryViewModel?
    
    @Published var temperature: Double {
        didSet {
            UserDefaults.standard.set(temperature, forKey: "lastTemperature")
        }
    }
    
    @Published var humidity: Double {
        didSet {
            UserDefaults.standard.set(humidity, forKey: "lastHumidity")
        }
    }
    
    @Published var settings: SettingsModel {
        didSet { saveSettings() }
    }
    
    @Published var temperatureUnit: SettingsModel.TemperatureUnit {
        didSet {
            settings.temperatureUnit = temperatureUnit
            saveSettings()
        }
    }
    
    var formattedTemp: String {
        String(format: "%.1f %@", convertedTemperature, settings.temperatureUnit.symbol)
    }
    
    var formattedHum: String {
        String(humidity) + "%"
    }
    
    var temperatureProperties: TemperatureProperties {
        return TemperatureProperties(value: temperature)
    }
    
    var humidityProperties: HumidityProperties {
        return HumidityProperties(value: humidity)
    }
    
    var thermometerImage: ThermometerImage {
        return ThermometerImage(value: temperature)
    }
    
    
    private var cancellables = Set<AnyCancellable>()
    private let service: EspService
    
    init(service: EspService = EspService()) {
        self.temperature = UserDefaults.standard.double(forKey: "lastTemperature")
        self.humidity = UserDefaults.standard.double(forKey: "lastHumidity")
        
        let loaded = Self.loadSettings()
        self.settings = loaded
        self.temperatureUnit = loaded.temperatureUnit
        
        self.service = service
        bindService()
    }
    
    
    private func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: "settings")
        }
    }
    
    private static func loadSettings() -> SettingsModel {
        if let data = UserDefaults.standard.data(forKey: "settings"),
           let decoded = try? JSONDecoder().decode(SettingsModel.self, from: data) {
            return decoded
        }
        return SettingsModel()
    }
    
    private var convertedTemperature: Double {
        switch settings.temperatureUnit {
        case .celsius:
            return temperature
        case .fahrenheit:
            return temperature * 9/5 + 32
        case .kelvin:
            return temperature + 273.15
        }
    }
    
    private func bindService() {
        service.$espResponse
            .receive(on: DispatchQueue.main)
            .sink { [weak self] data in
                guard let self = self else { return }

                if data.temperature != "waiting response",
                   let newTemp = Double(data.temperature),
                   newTemp != self.temperature
                {
                    self.historyViewModel?.addPoint(
                        temperature: newTemp,
                        humidity: self.humidity
                    )

                    self.temperature = newTemp
                }

                if data.humidity != "waiting response",
                   let newHum = Double(data.humidity),
                   newHum != self.humidity
                {
                    self.historyViewModel?.addPoint(
                        temperature: self.temperature,
                        humidity: newHum
                    )

                    self.humidity = newHum
                }
            }
            .store(in: &cancellables)
    }
    
//    private func bindService() {
//        service.$espResponse
//            .sink { [weak self] data in
//                if data.temperature != "waiting response" {
//                    self?.temperature = Double(data.temperature) ?? 0.00
//                }
//                
//                if data.humidity != "waiting response" {
//                    self?.humidity = Double(data.humidity) ?? 0.00
//                }
//            }
//            .store(in: &cancellables)
//    }
}
