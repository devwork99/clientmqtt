//
//  DashboardView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI

struct DashboardView: View {
    let status: MQTTClientManager.Status

    var body: some View {
        
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                HStack{
                    Spacer()
                    
                    Image("electric_motor")
                        .resizable()
                        .frame(width: 120, height: 120)
                    
                    Spacer()
                }
                
                
                Text("Welcome")
                    .font(.title2.weight(.semibold))

                Text("Use the menu to add an MQTT client and connect to a broker.")
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Text("Current status:")
                        .font(.subheadline.weight(.medium))
                    Text(status.label)
                        .font(.subheadline)
                        .foregroundStyle(statusColor)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Spacer()
            }
            .padding(20)
        }
        
        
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
    DashboardView(status: .disconnected)
}
