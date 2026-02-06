//
//  MQTTClientView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

struct MQTTClientView: View {
    @ObservedObject var viewModel: MQTTClientViewModel
    @State private var showDebugLogs = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Add MQTT Client")
                    .font(.title2.weight(.semibold))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Host")
                        .font(.subheadline.weight(.medium))
                    TextField("e.g. broker.hivemq.com", text: $viewModel.host)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    Text("Port")
                        .font(.subheadline.weight(.medium))
                    TextField("1883", text: $viewModel.port)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)

                    Text("Client ID")
                        .font(.subheadline.weight(.medium))
                    TextField("client id", text: $viewModel.clientId)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                HStack(spacing: 12) {
                    Button("Connect") {
                        viewModel.connect()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.manager.status == .connecting)

                    Button("Disconnect") {
                        viewModel.disconnect()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!viewModel.manager.status.isConnected && viewModel.manager.status != .connecting)
                }

                StatusCard(status: viewModel.manager.status)

                Divider()

                Text("Subscribe")
                    .font(.headline)

                TextField("Topic", text: $viewModel.subscribeTopic)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                Button("Subscribe") {
                    viewModel.subscribe()
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.manager.status.isConnected)

                Divider()

                Text("Publish")
                    .font(.headline)

                TextField("Topic", text: $viewModel.publishTopic)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                TextField("Message", text: $viewModel.publishMessage, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)

                Button("Publish") {
                    viewModel.publish()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.manager.status.isConnected)

                Divider()

                HStack {
                    Text("Message Log")
                        .font(.headline)
                    Spacer()
                    Button("Clear") {
                        viewModel.clearMessages()
                    }
                    .buttonStyle(.bordered)
                }

                MessageLogView(messages: viewModel.manager.messages)

                Divider()

                Toggle("Show Debug Logs", isOn: $showDebugLogs)
                    .font(.headline)

                if showDebugLogs {
                    HStack {
                        Text("Debug Logs")
                            .font(.headline)
                        Spacer()
                        Button("Clear") {
                            viewModel.clearDebugLogs()
                        }
                        .buttonStyle(.bordered)
                    }

                    DebugLogView(logs: viewModel.manager.debugLogs)
                }

                Text("Status updates reflect the broker's CONNACK response.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
    }
}

private struct StatusCard: View {
    let status: MQTTClientManager.Status

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Connection Status")
                .font(.headline)
            Text(status.label)
                .font(.subheadline)
                .foregroundStyle(statusColor)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var statusColor: Color {
        switch status {
        case .connected:
            return .green
        case .connecting:
            return .orange
        case .disconnected:
            return .secondary
        case .error:
            return .red
        }
    }
}

#Preview {
    MQTTClientView(viewModel: MQTTClientViewModel(manager: MQTTClientManager()))
}

private struct MessageLogView: View {
    let messages: [MQTTClientManager.MQTTMessage]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(messages) { message in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(directionLabel(message.direction))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(directionColor(message.direction))
                        Spacer()
                        Text(message.timestamp, style: .time)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text("Topic: \(message.topic)")
                        .font(.subheadline.weight(.medium))
                    Text(message.payload)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(message.size) bytes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private func directionLabel(_ direction: MQTTClientManager.MQTTMessage.Direction) -> String {
        switch direction {
        case .incoming:
            return "INCOMING"
        case .outgoing:
            return "OUTGOING"
        case .system:
            return "SYSTEM"
        }
    }

    private func directionColor(_ direction: MQTTClientManager.MQTTMessage.Direction) -> Color {
        switch direction {
        case .incoming:
            return .green
        case .outgoing:
            return .blue
        case .system:
            return .orange
        }
    }
}

private struct DebugLogView: View {
    let logs: [MQTTClientManager.DebugLog]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 8) {
            ForEach(logs) { log in
                HStack(alignment: .top, spacing: 8) {
                    Text(log.timestamp, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(log.message)
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }
}
