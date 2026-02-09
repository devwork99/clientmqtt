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
        .task { viewModel.connectOnLaunch() }
    }

    private var mainContent: some View {
        TabView(selection: $viewModel.selectedTab) {
            homeTab
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(RootTab.home)

            placeholderTab(title: "Map")
                .tabItem {
                    Image(systemName: "map")
                    Text("Map")
                }
                .tag(RootTab.map)

            placeholderTab(title: "Stats")
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
                .tag(RootTab.stats)

            placeholderTab(title: "Profile")
                .tabItem {
                    Image(systemName: "person.2")
                    Text("Profile")
                }
                .tag(RootTab.profile)

            NavigationStack {
                SettingsView(viewModel: viewModel.settingsViewModel)
            }
            .tabItem {
                Image(systemName: "slider.horizontal.3")
                Text("Settings")
            }
            .tag(RootTab.settings)
        }
        .tint(accent_color)
        .background(Color(red: 29/255, green: 31/255, blue: 29/255))
    }

    private var homeTab: some View {
        NavigationStack {
            Group {
                switch viewModel.selectedItem {
                case .dashboard:
                    DashboardView(viewModel: viewModel.dashboardViewModel)
                case .mqttClient:
                    MQTTClientView(viewModel: viewModel.mqttClientViewModel)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    NavigationLink {
                        NotificationsView(viewModel: viewModel.notificationsViewModel)
                    } label: {
                        Image(systemName: "bell")
                    }

                    Button {
                        viewModel.toggleMenu(!viewModel.isMenuOpen)
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
            }
        }
    }

    private func placeholderTab(title: String) -> some View {
        NavigationStack {
            ZStack {
                Color.black.opacity(0.95)
                    .ignoresSafeArea()
                Text("\(title)\nComing soon")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }
}

#Preview {
    ContentView()
}
