//
//  SideMenuView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

enum MenuItem: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case mqttClient = "MQTT Client"

    var id: String { rawValue }
}

struct SideMenuView: View {
    let selected: MenuItem
    let onSelect: (MenuItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ClientMQTT")
                .font(.title2.weight(.semibold))
                .padding(.top, 32)

            ForEach(MenuItem.allCases) { item in
                Button(action: { onSelect(item) }) {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(selected == item ? Color.blue : Color.gray.opacity(0.5))
                            .frame(width: 8, height: 8)
                        Text(item.rawValue)
                            .font(.headline)
                            .foregroundStyle(selected == item ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.15), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

#Preview {
    SideMenuView(selected: .dashboard, onSelect: { _ in })
}
