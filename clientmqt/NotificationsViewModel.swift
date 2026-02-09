//
//  NotificationsViewModel.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 09/02/2026.
//

import Foundation

struct NotificationItem: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let timestamp: String
}

final class NotificationsViewModel: ObservableObject {
    @Published private(set) var notifications: [NotificationItem] = [
        NotificationItem(title: "Battery low", detail: "Battery dropped below 20%.", timestamp: "2m ago"),
        NotificationItem(title: "Ride summary", detail: "Last ride: 12.4 km.", timestamp: "1h ago"),
        NotificationItem(title: "Firmware update", detail: "New firmware available.", timestamp: "Yesterday")
    ]
}
