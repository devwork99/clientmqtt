//
//  MQTTClientViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import Foundation

final class MQTTClientViewModel: ObservableObject {
    @Published var host: String = "172.20.0.203"
    @Published var port: String = "1884"
    @Published var clientId: String = "clientmqt-ios"
    @Published var subscribeTopic: String = "moto/battery"
    @Published var publishTopic: String = "test/clientmqt"
    @Published var publishMessage: String = "Hello MQTT"

    let manager: MQTTClientManager

    init(manager: MQTTClientManager) {
        self.manager = manager
    }

    func connect() {
        let resolvedPort = UInt16(port) ?? 1884
        manager.connect(host: host, port: resolvedPort, clientId: clientId)
    }

    func disconnect() {
        manager.disconnect()
    }

    func subscribe() {
        manager.subscribe(to: subscribeTopic)
    }

    func publish() {
        manager.publish(to: publishTopic, message: publishMessage)
    }

    func clearMessages() {
        manager.clearMessages()
    }

    func clearDebugLogs() {
        manager.clearDebugLogs()
    }
}
