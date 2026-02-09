//
//  DashboardViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 09/02/2026.
//

import Combine
import Foundation

final class DashboardViewModel: ObservableObject {
    @Published private(set) var batteryPercentage: Int = 20
    @Published private(set) var status: MQTTClientManager.Status = .disconnected

    let greetingName: String
    let vehicleId: String
    let batteryTopic: String

    private let manager: MQTTClientManager
    private var cancellables = Set<AnyCancellable>()

    init(
        manager: MQTTClientManager,
        batteryTopic: String,
        greetingName: String = "Alex",
        vehicleId: String = "1FA6P8CF3E5100000"
    ) {
        self.manager = manager
        self.batteryTopic = batteryTopic
        self.greetingName = greetingName
        self.vehicleId = vehicleId

        manager.$status
            .receive(on: DispatchQueue.main)
            .assign(to: &$status)

        manager.$messages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] messages in
                guard let self else { return }
                guard let latest = messages.last(where: { $0.topic == self.batteryTopic }) else { return }
                guard let value = Self.parseBatteryPercentage(from: latest.payload) else { return }
                self.batteryPercentage = value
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
