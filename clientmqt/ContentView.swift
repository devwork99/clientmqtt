//
//  ContentView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()

    private let menuWidth: CGFloat = 260

    var body: some View {
        ZStack(alignment: .leading) {
            mainContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: viewModel.isMenuOpen ? menuWidth : 0)
                .disabled(viewModel.isMenuOpen)
                .overlay {
                    if viewModel.isMenuOpen {
                        Color.black.opacity(0.25)
                            .ignoresSafeArea()
                            .onTapGesture { viewModel.toggleMenu(false) }
                    }
                }

            SideMenuView(selected: viewModel.selectedItem, onSelect: viewModel.selectMenuItem)
                .frame(width: menuWidth)
                .offset(x: viewModel.isMenuOpen ? 0 : -menuWidth)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: viewModel.isMenuOpen)
    }

    private var mainContent: some View {
        NavigationStack {
            Group {
                switch viewModel.selectedItem {
                case .dashboard:
                    DashboardView(status: viewModel.mqttManager.status)
                case .mqttClient:
                    MQTTClientView(viewModel: viewModel.mqttClientViewModel)
                }
            }
            .navigationTitle(viewModel.selectedItem.rawValue)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        viewModel.toggleMenu(!viewModel.isMenuOpen)
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
