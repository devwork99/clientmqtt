//
//  MQTTClientManager.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import Foundation
import Network

final class MQTTClientManager: ObservableObject {
    struct MQTTMessage: Identifiable {
        enum Direction {
            case incoming
            case outgoing
            case system
        }

        let id = UUID()
        let topic: String
        let payload: String
        let size: Int
        let timestamp: Date
        let direction: Direction
    }

    struct DebugLog: Identifiable {
        let id = UUID()
        let timestamp: Date
        let message: String
    }

    enum Status: Equatable {
        case disconnected
        case connecting
        case connected
        case error(String)

        var label: String {
            switch self {
            case .disconnected:
                return "Disconnected"
            case .connecting:
                return "Connecting"
            case .connected:
                return "Connected"
            case .error(let message):
                return "Error: \(message)"
            }
        }

        var isConnected: Bool {
            if case .connected = self {
                return true
            }
            return false
        }
    }

    @Published private(set) var status: Status = .disconnected
    @Published private(set) var messages: [MQTTMessage] = []
    @Published private(set) var debugLogs: [DebugLog] = []

    private let queue = DispatchQueue(label: "mqtt.connection.queue")
    private var connection: NWConnection?
    private var receiveBuffer = Data()
    private var nextPacketId: UInt16 = 1
    private var connectionId: UUID?

    func connect(host: String, port: UInt16, clientId: String, keepAlive: UInt16 = 60) {
        guard !host.isEmpty, !clientId.isEmpty else {
            setStatus(.error("Host and Client ID are required"))
            return
        }

        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            setStatus(.error("Invalid port"))
            return
        }

        disconnect()
        setStatus(.connecting)
        appendDebugLog("Connecting to \(host):\(port) clientId=\(clientId)")

        let conn = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .tcp)
        let currentId = UUID()
        connectionId = currentId
        connection = conn

        conn.stateUpdateHandler = { [weak self] state in
            guard let self else { return }
            guard self.connectionId == currentId else { return }
            self.appendDebugLog("Connection state: \(state)")
            switch state {
            case .ready:
                self.sendConnectPacket(clientId: clientId, keepAlive: keepAlive)
                self.receiveConnAck()
            case .failed(let error):
                self.setStatus(.error(error.localizedDescription))
                self.disconnect()
            case .cancelled:
                if case .connecting = self.status {
                    self.setStatus(.disconnected)
                }
            default:
                break
            }
        }

        conn.start(queue: queue)
    }

    func disconnect() {
        appendDebugLog("Disconnect requested")
        connection?.cancel()
        connection = nil
        connectionId = nil
        receiveBuffer.removeAll()
        if case .error = status {
            return
        }
        setStatus(.disconnected)
    }

    func subscribe(to topic: String) {
        guard status.isConnected else {
            appendSystemMessage(topic: "System", payload: "Connect before subscribing.")
            return
        }
        guard !topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            appendSystemMessage(topic: "System", payload: "Topic is required.")
            return
        }
        let packetId = nextPacketIdentifier()
        let packet = buildSubscribePacket(topic: topic, packetId: packetId)
        sendPacket(packet, context: "SUBSCRIBE") { [weak self] in
            self?.appendOutgoingMessage(topic: topic, payload: "SUBSCRIBE", size: packet.count)
            self?.appendDebugLog("Sent SUBSCRIBE (id: \(packetId)) topic=\(topic)")
        }
    }

    func publish(to topic: String, message: String) {
        guard status.isConnected else {
            appendSystemMessage(topic: "System", payload: "Connect before publishing.")
            return
        }
        guard !topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            appendSystemMessage(topic: "System", payload: "Topic is required.")
            return
        }
        let packet = buildPublishPacket(topic: topic, payload: message)
        sendPacket(packet, context: "PUBLISH") { [weak self] in
            self?.appendOutgoingMessage(topic: topic, payload: message, size: packet.count)
            self?.appendDebugLog("Sent PUBLISH topic=\(topic) bytes=\(packet.count)")
        }
    }

    func clearMessages() {
        DispatchQueue.main.async {
            self.messages.removeAll()
        }
    }

    func clearDebugLogs() {
        DispatchQueue.main.async {
            self.debugLogs.removeAll()
        }
    }

    private func sendConnectPacket(clientId: String, keepAlive: UInt16) {
        let packet = buildConnectPacket(clientId: clientId, keepAlive: keepAlive)
        sendPacket(packet, context: "CONNECT", completion: nil)
    }

    private func sendPacket(_ data: Data, context: String, completion: (() -> Void)?) {
        guard let connection else {
            appendDebugLog("\(context) aborted: connection is nil")
            return
        }
        connection.send(content: data, completion: .contentProcessed { [weak self] error in
            if let error {
                self?.setStatus(.error("\(context) failed: \(error.localizedDescription)"))
                self?.disconnect()
                return
            }
            self?.appendDebugLog("\(context) sent (\(data.count) bytes)")
            completion?()
        })
    }

    private func receiveConnAck() {
        guard let connection else {
            appendDebugLog("CONNACK receive aborted: connection is nil")
            return
        }
        connection.receive(minimumIncompleteLength: 2, maximumLength: 1024) { [weak self] data, _, isComplete, error in
            guard let self else { return }
            guard self.connection === connection else { return }

            if let error {
                self.setStatus(.error(error.localizedDescription))
                self.disconnect()
                return
            }

            if let data {
                self.appendDebugLog("Received \(data.count) bytes during CONNACK")
                self.receiveBuffer.append(data)
                if let result = self.parseConnAck(from: self.receiveBuffer) {
                    switch result {
                    case .success:
                        self.setStatus(.connected)
                        self.appendSystemMessage(topic: "System", payload: "Connected.")
                        self.receiveBuffer.removeAll()
                        self.receiveLoop()
                    case .failure(let message):
                        self.setStatus(.error(message))
                        self.disconnect()
                    }
                    return
                }
            }

            if isComplete {
                self.setStatus(.error("Connection closed"))
                self.disconnect()
                return
            }

            self.receiveConnAck()
        }
    }

    private func receiveLoop() {
        guard let connection else {
            appendDebugLog("Receive loop aborted: connection is nil")
            return
        }
        connection.receive(minimumIncompleteLength: 2, maximumLength: 4096) { [weak self] data, _, isComplete, error in
            guard let self else { return }
            guard self.connection === connection else { return }

            if let error {
                self.setStatus(.error(error.localizedDescription))
                self.disconnect()
                return
            }

            if let data, !data.isEmpty {
                self.appendDebugLog("Received \(data.count) bytes")
                self.receiveBuffer.append(data)
                self.parsePackets()
            }

            if isComplete {
                self.setStatus(.error("Connection closed"))
                self.disconnect()
                return
            }

            self.receiveLoop()
        }
    }

    private func parsePackets() {
        while true {
            guard receiveBuffer.count >= 2 else { return }
            guard let (remainingLength, lengthBytes) = decodeRemainingLength(in: receiveBuffer, startIndex: 1) else {
                return
            }
            let totalLength = 1 + lengthBytes + remainingLength
            guard receiveBuffer.count >= totalLength else { return }
            let packet = receiveBuffer.subdata(in: 0..<totalLength)
            receiveBuffer.removeSubrange(0..<totalLength)
            handlePacket(packet, remainingLengthBytes: lengthBytes)
        }
    }

    private func handlePacket(_ packet: Data, remainingLengthBytes: Int) {
        guard packet.count >= 2 else { return }
        let fixedHeader = packet[0]
        let packetType = fixedHeader >> 4
        let startIndex = 1 + remainingLengthBytes

        switch packetType {
        case 3:
            handlePublishPacket(packet, startIndex: startIndex, fixedHeader: fixedHeader)
        case 9:
            handleSubAckPacket(packet, startIndex: startIndex)
        default:
            appendDebugLog("Unhandled packet type: \(packetType)")
            break
        }
    }

    private func handlePublishPacket(_ packet: Data, startIndex: Int, fixedHeader: UInt8) {
        guard packet.count > startIndex + 1 else { return }
        let qos = (fixedHeader & 0x06) >> 1
        let topicLengthMsb = packet[startIndex]
        let topicLengthLsb = packet[startIndex + 1]
        let topicLength = Int(topicLengthMsb) << 8 | Int(topicLengthLsb)
        let topicStart = startIndex + 2
        let topicEnd = topicStart + topicLength
        guard packet.count >= topicEnd else { return }
        let topicData = packet.subdata(in: topicStart..<topicEnd)
        let topic = String(decoding: topicData, as: UTF8.self)

        var payloadStart = topicEnd
        if qos > 0 {
            payloadStart += 2
        }
        guard packet.count >= payloadStart else { return }
        let payloadData = packet.subdata(in: payloadStart..<packet.count)
        let payload = String(decoding: payloadData, as: UTF8.self)
        appendIncomingMessage(topic: topic, payload: payload, size: payloadData.count)
        appendDebugLog("Parsed PUBLISH topic=\(topic) qos=\(qos) bytes=\(payloadData.count)")
    }

    private func handleSubAckPacket(_ packet: Data, startIndex: Int) {
        guard packet.count >= startIndex + 2 else { return }
        let packetId = UInt16(packet[startIndex]) << 8 | UInt16(packet[startIndex + 1])
        appendSystemMessage(topic: "System", payload: "SUBACK received (id: \(packetId)).")
        appendDebugLog("Parsed SUBACK id=\(packetId)")
    }

    private enum ConnAckResult {
        case success
        case failure(String)
    }

    private func parseConnAck(from data: Data) -> ConnAckResult? {
        guard data.count >= 4 else { return nil }
        let bytes = [UInt8](data.prefix(4))
        guard bytes[0] == 0x20, bytes[1] == 0x02 else {
            return .failure("Invalid CONNACK")
        }
        let returnCode = bytes[3]
        if returnCode == 0 {
            return .success
        }
        let message: String
        switch returnCode {
        case 1:
            message = "Unacceptable protocol version"
        case 2:
            message = "Identifier rejected"
        case 3:
            message = "Server unavailable"
        case 4:
            message = "Bad username or password"
        case 5:
            message = "Not authorized"
        default:
            message = "Connection refused (\(returnCode))"
        }
        return .failure(message)
    }

    private func buildConnectPacket(clientId: String, keepAlive: UInt16) -> Data {
        var variableHeader = Data()
        variableHeader.append(contentsOf: [0x00, 0x04])
        variableHeader.append(contentsOf: [0x4D, 0x51, 0x54, 0x54])
        variableHeader.append(0x04) // Protocol level 3.1.1
        variableHeader.append(0x02) // Clean session
        variableHeader.append(contentsOf: [UInt8(keepAlive >> 8), UInt8(keepAlive & 0xFF)])

        var payload = Data()
        let clientIdBytes = [UInt8](clientId.utf8)
        payload.append(contentsOf: [UInt8(clientIdBytes.count >> 8), UInt8(clientIdBytes.count & 0xFF)])
        payload.append(contentsOf: clientIdBytes)

        let remainingLength = variableHeader.count + payload.count
        var fixedHeader = Data()
        fixedHeader.append(0x10) // CONNECT
        fixedHeader.append(contentsOf: encodeRemainingLength(remainingLength))

        var packet = Data()
        packet.append(fixedHeader)
        packet.append(variableHeader)
        packet.append(payload)
        return packet
    }

    private func buildSubscribePacket(topic: String, packetId: UInt16) -> Data {
        var variableHeader = Data()
        variableHeader.append(contentsOf: [UInt8(packetId >> 8), UInt8(packetId & 0xFF)])

        let topicBytes = [UInt8](topic.utf8)
        var payload = Data()
        payload.append(contentsOf: [UInt8(topicBytes.count >> 8), UInt8(topicBytes.count & 0xFF)])
        payload.append(contentsOf: topicBytes)
        payload.append(0x00) // QoS 0

        let remainingLength = variableHeader.count + payload.count
        var fixedHeader = Data()
        fixedHeader.append(0x82) // SUBSCRIBE + QoS1 flag
        fixedHeader.append(contentsOf: encodeRemainingLength(remainingLength))

        var packet = Data()
        packet.append(fixedHeader)
        packet.append(variableHeader)
        packet.append(payload)
        return packet
    }

    private func buildPublishPacket(topic: String, payload: String) -> Data {
        let topicBytes = [UInt8](topic.utf8)
        let payloadBytes = [UInt8](payload.utf8)

        var variableHeader = Data()
        variableHeader.append(contentsOf: [UInt8(topicBytes.count >> 8), UInt8(topicBytes.count & 0xFF)])
        variableHeader.append(contentsOf: topicBytes)

        var payloadData = Data()
        payloadData.append(contentsOf: payloadBytes)

        let remainingLength = variableHeader.count + payloadData.count
        var fixedHeader = Data()
        fixedHeader.append(0x30) // PUBLISH QoS0
        fixedHeader.append(contentsOf: encodeRemainingLength(remainingLength))

        var packet = Data()
        packet.append(fixedHeader)
        packet.append(variableHeader)
        packet.append(payloadData)
        return packet
    }

    private func encodeRemainingLength(_ value: Int) -> [UInt8] {
        var encoded = [UInt8]()
        var x = value
        repeat {
            var byte = UInt8(x % 128)
            x /= 128
            if x > 0 {
                byte |= 0x80
            }
            encoded.append(byte)
        } while x > 0
        return encoded
    }

    private func decodeRemainingLength(in data: Data, startIndex: Int) -> (value: Int, bytes: Int)? {
        var multiplier = 1
        var value = 0
        var index = startIndex
        var bytes = 0

        while true {
            guard index < data.count else { return nil }
            let encodedByte = Int(data[index])
            value += (encodedByte & 127) * multiplier
            bytes += 1
            if (encodedByte & 128) == 0 {
                break
            }
            multiplier *= 128
            if multiplier > 128 * 128 * 128 {
                return nil
            }
            index += 1
        }
        return (value, bytes)
    }

    private func nextPacketIdentifier() -> UInt16 {
        let current = nextPacketId
        if nextPacketId == UInt16.max {
            nextPacketId = 1
        } else {
            nextPacketId += 1
        }
        return current
    }

    private func appendIncomingMessage(topic: String, payload: String, size: Int) {
        appendMessage(topic: topic, payload: payload, size: size, direction: .incoming)
    }

    private func appendOutgoingMessage(topic: String, payload: String, size: Int) {
        appendMessage(topic: topic, payload: payload, size: size, direction: .outgoing)
    }

    private func appendSystemMessage(topic: String, payload: String) {
        appendMessage(topic: topic, payload: payload, size: payload.utf8.count, direction: .system)
    }

    private func appendMessage(topic: String, payload: String, size: Int, direction: MQTTMessage.Direction) {
        let entry = MQTTMessage(topic: topic, payload: payload, size: size, timestamp: Date(), direction: direction)
        DispatchQueue.main.async {
            self.messages.append(entry)
            if self.messages.count > 200 {
                self.messages.removeFirst(self.messages.count - 200)
            }
        }
    }

    private func appendDebugLog(_ message: String) {
        let entry = DebugLog(timestamp: Date(), message: message)
        DispatchQueue.main.async {
            self.debugLogs.append(entry)
            if self.debugLogs.count > 300 {
                self.debugLogs.removeFirst(self.debugLogs.count - 300)
            }
        }
    }

    private func setStatus(_ newStatus: Status) {
        DispatchQueue.main.async {
            self.status = newStatus
        }
    }
}
