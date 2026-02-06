//
//  AppViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import Foundation

final class AppViewModel: ObservableObject {
    @Published var isMenuOpen = false
    @Published var selectedItem: MenuItem = .dashboard

    let mqttManager: MQTTClientManager
    let mqttClientViewModel: MQTTClientViewModel

    init(mqttManager: MQTTClientManager = MQTTClientManager()) {
        self.mqttManager = mqttManager
        self.mqttClientViewModel = MQTTClientViewModel(manager: mqttManager)
    }

    func toggleMenu(_ isOpen: Bool) {
        isMenuOpen = isOpen
    }

    func selectMenuItem(_ item: MenuItem) {
        selectedItem = item
        toggleMenu(false)
    }
}
