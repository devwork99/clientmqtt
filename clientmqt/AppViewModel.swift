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
    @Published var selectedTab: RootTab = .home

    let mqttManager: MQTTClientManager
    let mqttClientViewModel: MQTTClientViewModel
    let dashboardViewModel: DashboardViewModel
    let notificationsViewModel: NotificationsViewModel

    init(mqttManager: MQTTClientManager = MQTTClientManager()) {
        self.mqttManager = mqttManager
        self.mqttClientViewModel = MQTTClientViewModel(manager: mqttManager)
        self.dashboardViewModel = DashboardViewModel(
            manager: mqttManager,
            batteryTopic: "moto/battery"
        )
        self.notificationsViewModel = NotificationsViewModel()
    }

    func toggleMenu(_ isOpen: Bool) {
        isMenuOpen = isOpen
    }

    func selectMenuItem(_ item: MenuItem) {
        selectedItem = item
        toggleMenu(false)
    }
}

enum RootTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case map = "Map"
    case stats = "Stats"
    case profile = "Profile"
    case settings = "Settings"

    var id: String { rawValue }
}
