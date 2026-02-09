//
//  SettingsView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 09/02/2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Section("MQTT") {
                Toggle("Log incoming updates", isOn: $viewModel.isLoggingEnabled)
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView(viewModel: SettingsViewModel())
    }
}
