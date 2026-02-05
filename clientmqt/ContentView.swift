//
//  ContentView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var isMenuOpen = false
    @State private var selectedItem: MenuItem = .dashboard
    @StateObject private var mqttManager = MQTTClientManager()

    private let menuWidth: CGFloat = 260

    var body: some View {
        ZStack(alignment: .leading) {
            mainContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: isMenuOpen ? menuWidth : 0)
                .disabled(isMenuOpen)
                .overlay {
                    if isMenuOpen {
                        Color.black.opacity(0.25)
                            .ignoresSafeArea()
                            .onTapGesture { toggleMenu(false) }
                    }
                }

            SideMenuView(selected: selectedItem, onSelect: handleMenuSelection)
                .frame(width: menuWidth)
                .offset(x: isMenuOpen ? 0 : -menuWidth)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: isMenuOpen)
    }

    private var mainContent: some View {
        NavigationStack {
            Group {
                switch selectedItem {
                case .dashboard:
                    DashboardView(status: mqttManager.status)
                case .mqttClient:
                    MQTTClientView(manager: mqttManager)
                }
            }
            .navigationTitle(selectedItem.rawValue)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        toggleMenu(!isMenuOpen)
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
            }
        }
    }

    private func handleMenuSelection(_ item: MenuItem) {
        selectedItem = item
        toggleMenu(false)
    }

    private func toggleMenu(_ isOpen: Bool) {
        withAnimation {
            isMenuOpen = isOpen
        }
    }
}

#Preview {
    ContentView()
}
