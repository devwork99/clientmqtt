//
//  MQTTClientView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

struct MQTTClientView: View {
    @ObservedObject var manager: MQTTClientManager

    @State private var host = "172.20.0.203"
    @State private var port = "1884"
    @State private var clientId = "clientmqt-ios"
    @State private var subscribeTopic = "moto/battery"
    @State private var publishTopic = "test/clientmqt"
    @State private var publishMessage = "Hello MQTT"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Add MQTT Client")
                    .font(.title2.weight(.semibold))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Host")
                        .font(.subheadline.weight(.medium))
                    TextField("e.g. broker.hivemq.com", text: $host)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    Text("Port")
                        .font(.subheadline.weight(.medium))
                    TextField("1883", text: $port)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)

                    Text("Client ID")
                        .font(.subheadline.weight(.medium))
                    TextField("client id", text: $clientId)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                HStack(spacing: 12) {
                    Button("Connect") {
                        let resolvedPort = UInt16(port) ?? 1883
                        manager.connect(host: host, port: resolvedPort, clientId: clientId)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(manager.status == .connecting)

                    Button("Disconnect") {
                        manager.disconnect()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!manager.status.isConnected && manager.status != .connecting)
                }

                StatusCard(status: manager.status)

                Divider()

                Text("Subscribe")
                    .font(.headline)

                TextField("Topic", text: $subscribeTopic)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                Button("Subscribe") {
                    manager.subscribe(to: subscribeTopic)
                }
                .buttonStyle(.bordered)
                .disabled(!manager.status.isConnected)

                Divider()

                Text("Publish")
                    .font(.headline)

                TextField("Topic", text: $publishTopic)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                TextField("Message", text: $publishMessage, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)

                Button("Publish") {
                    manager.publish(to: publishTopic, message: publishMessage)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!manager.status.isConnected)

                Divider()

                HStack {
                    Text("Message Log")
                        .font(.headline)
                    Spacer()
                    Button("Clear") {
                        manager.clearMessages()
                    }
                    .buttonStyle(.bordered)
                }

                MessageLogView(messages: manager.messages)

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
    MQTTClientView(manager: MQTTClientManager())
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
