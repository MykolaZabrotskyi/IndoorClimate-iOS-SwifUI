//
//  EspService.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 18.11.2025.
//

import SwiftUI
import SwiftMQTT
import Combine

class EspService: NSObject, ObservableObject, MQTTSessionDelegate {

    @Published var espResponse = EspResponse()
    
    private var mqtt: MQTTSession!

    override init() {
        super.init()
        connect()
    }

    deinit {
        mqtt.disconnect()
        mqtt.delegate = nil
        print("Disconnected")
    }

    func connect() {
        let clientID = "iOSClient-\(UUID().uuidString.prefix(6))"

        mqtt = MQTTSession(
            host: "2610881802de4755b572ad2d3dd64a0f.s1.eu.hivemq.cloud",
            port: 8883,
            clientID: clientID,
            cleanSession: true,
            keepAlive: 60,
            useSSL: true
        )

        mqtt.username = "mykolaz"
        mqtt.password = "Vbrjkf13542"
        mqtt.delegate = self

        mqtt.connect { [weak self] error in
            guard let self = self else { return }

            if error != .none {
                print("Connection failed:", error)
                return
            }

            print("Connected to HiveMQ Cloud")

            self.mqtt.subscribe(to: MqttTopic.temperature, delivering: .atLeastOnce) { [weak self] error in
                guard self != nil else { return }
                print("Subscribed to temperature")
            }

            mqtt.subscribe(to: MqttTopic.humidity, delivering: .atLeastOnce) { [weak self] error in
                guard self != nil else { return }
                print("Subscribed to humidity")
            }
        }
    }
    
    func mqttDidReceive(message: MQTTMessage, from session: MQTTSession) {
        let topic = message.topic
        let value = String(data: message.payload, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        print("Received \(topic): \(value)")
        
        DispatchQueue.main.async {
            switch topic {
            case MqttTopic.temperature:
                self.espResponse.temperature = value

            case MqttTopic.humidity:
                self.espResponse.humidity = value

            default:
                break
            }
            
            // DELETE
            
            self.calculateAndSendComfort()
            
            // DELETE
            
        }
    }

    // DELETE

    private func calculateAndSendComfort() {
        guard
            let t = Double(espResponse.temperature),
            let h = Double(espResponse.humidity)
        else { return }

        let comfort = t - (0.55 - 0.0055 * h) * (t - 14.5)
        let comfortStr = String(format: "%.2f", comfort)

        guard let data = comfortStr.data(using: .utf8) else { return }

        mqtt.publish(
            data,
            in: MqttTopic.comfortOut,
            delivering: .atLeastOnce,
            retain: false,
            completion: nil
        )

        print("Sent comfort index:", comfortStr)
    }
    
    // DELETE
    
    func mqttDidDisconnect(session: MQTTSession, error: MQTTSessionError) {
        print("MQTT disconnected:", error)
    }

    func mqttDidAcknowledgePing(from session: MQTTSession) {
        print("Ping acknowledged")
    }
}
