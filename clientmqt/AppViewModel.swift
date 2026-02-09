//
//  AppViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import UIKit
import Foundation

final class AppViewModel: ObservableObject {
    @Published var isMenuOpen = false
    @Published var selectedItem: MenuItem = .dashboard
    @Published var selectedTab: RootTab = .home
    @Published private(set) var hasConnectedOnLaunch = false

    let mqttManager: MQTTClientManager
    let mqttClientViewModel: MQTTClientViewModel
    let dashboardViewModel: DashboardViewModel
    let notificationsViewModel: NotificationsViewModel
    let settingsViewModel: SettingsViewModel

    init(mqttManager: MQTTClientManager = MQTTClientManager()) {
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground() // Make it opaque
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
//        let navAppearance = UINavigationBarAppearance()
//        navAppearance.configureWithOpaqueBackground()
//        UINavigationBar.appearance().standardAppearance = navAppearance
//        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        
        
        self.mqttManager = mqttManager
        self.mqttClientViewModel = MQTTClientViewModel(manager: mqttManager)
        self.settingsViewModel = SettingsViewModel()
        self.dashboardViewModel = DashboardViewModel(
            manager: mqttManager,
            settings: mqttClientViewModel,
            loggingSettings: settingsViewModel,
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

    func connectOnLaunch() {
        guard !hasConnectedOnLaunch else { return }
        hasConnectedOnLaunch = true
        dashboardViewModel.connect()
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
