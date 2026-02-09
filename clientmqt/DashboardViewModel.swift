//
//  DashboardViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 09/02/2026.
//

import SwiftUI
import Combine
import Foundation


final class DashboardViewModel: ObservableObject {
    @Published private(set) var batteryPercentage: Int = 20
    @Published private(set) var status: MQTTClientManager.Status = .disconnected
    @Published private(set) var updatePulse: Bool = false

    let greetingName: String
    let vehicleId: String
    let batteryTopic: String
    let topics: [String]

    private let manager: MQTTClientManager
    private let settings: MQTTClientViewModel
    private let loggingSettings: SettingsViewModel
    private var cancellables = Set<AnyCancellable>()

    init(
        manager: MQTTClientManager,
        settings: MQTTClientViewModel,
        loggingSettings: SettingsViewModel,
        batteryTopic: String,
        greetingName: String = "Alex",
        vehicleId: String = "1FA6P8CF3E5100000"
    ) {
        self.manager = manager
        self.settings = settings
        self.loggingSettings = loggingSettings
        self.batteryTopic = batteryTopic
        self.greetingName = greetingName
        self.vehicleId = vehicleId
        self.topics = [
            batteryTopic,
            "moto/speed",
            "moto/gear",
            "moto/range",
            "moto/temperature"
        ]

        manager.$status
            .receive(on: DispatchQueue.main)
            .assign(to: &$status)

        manager.$messages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] messages in
                guard let self else { return }
                guard let latest = messages.last else { return }
                if latest.topic == self.batteryTopic,
                   let value = Self.parseBatteryPercentage(from: latest.payload) {
                    self.batteryPercentage = value
                }
                if self.topics.contains(latest.topic) {
                    self.triggerPulse()
                    if self.loggingSettings.isLoggingEnabled {
                        print("[MQTT] topic=\(latest.topic) payload=\(latest.payload)")
                    }
                }
            }
            .store(in: &cancellables)

        manager.$status
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self else { return }
                if case .connected = status {
                    self.subscribeToTopics()
                }
            }
            .store(in: &cancellables)
    }

    var batteryProgress: Double {
        Double(batteryPercentage) / 100.0
    }

    var statusLabel: String {
        switch status {
        case .connected:
            return "Online"
        case .connecting:
            return "Connecting"
        case .disconnected:
            return "Offline"
        case .error:
            return "Error"
        }
    }

    func connect() {
        let resolvedPort = UInt16(settings.port) ?? 1884
        manager.connect(host: settings.host, port: resolvedPort, clientId: settings.clientId)
    }

    func disconnect() {
        manager.disconnect()
    }

    func toggleConnection() {
        if manager.status.isConnected {
            disconnect()
        } else {
            connect()
        }
    }

    private func subscribeToTopics() {
        topics.forEach { manager.subscribe(to: $0) }
    }

    private func triggerPulse() {
        withAnimation(.easeOut(duration: 0.2)) {
            updatePulse = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            withAnimation(.easeOut(duration: 0.2)) {
                self?.updatePulse = false
            }
        }
    }

    private static func parseBatteryPercentage(from payload: String) -> Int? {
        let cleaned = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        if let intValue = Int(cleaned) {
            return clamp(intValue)
        }
        if let doubleValue = Double(cleaned) {
            return clamp(Int(doubleValue.rounded()))
        }
        return nil
    }

    private static func clamp(_ value: Int) -> Int {
        min(max(value, 0), 100)
    }
}
