//
//  DashboardView.swift
//  clientmqt
//
//  Created by Yasir Muhammad on 05/02/2026.
//

import SwiftUI


let accent_color = Color(red: 0.15, green: 0.95, blue: 0.35)

struct DashboardView: View {
    @ObservedObject var viewModel: DashboardViewModel

    var body: some View {
        ZStack {
            background
            
            VStack(alignment: .leading, spacing: 20) {
                header
                vehicleInfo
                batteryRing
                controls
                statsCard
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            .padding(.bottom, 24)
            
        }
        .ignoresSafeArea()
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.06, green: 0.07, blue: 0.08),
                Color(red: 0.05, green: 0.18, blue: 0.12),
                Color(red: 0.02, green: 0.32, blue: 0.20)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Hi, \(viewModel.greetingName)!")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            Text("Ready to ride?")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    private var vehicleInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(viewModel.vehicleId)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)

            HStack(spacing: 8) {
                Image(systemName: "bolt.fill")
                    .font(.caption)
                    .foregroundStyle(.black)
                Text("\(viewModel.batteryPercentage)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.black)
                Circle()
                    .fill(Color.black.opacity(0.7))
                    .frame(width: 6, height: 6)
                    .scaleEffect(viewModel.updatePulse ? 1.6 : 1.0)
                    .opacity(viewModel.updatePulse ? 0.2 : 0.9)
                    .animation(.easeOut(duration: 0.2), value: viewModel.updatePulse)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(accent_color)
            .clipShape(Capsule())
        }
    }

    private var batteryRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 14)

            Circle()
                .trim(from: 0, to: viewModel.batteryProgress)
                .stroke(
                    LinearGradient(
                        colors: [Color(red: 0.18, green: 0.96, blue: 0.36), Color(red: 0.07, green: 0.65, blue: 0.28)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: viewModel.batteryPercentage)

            Image("electric_motor")
                .resizable()
                .scaledToFit()
                .padding(46)

            HStack {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.25))
                    .clipShape(Circle())

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.25))
                    .clipShape(Circle())
            }
            .padding(.horizontal, 0)
        }
        .frame(height: 280)
        .padding(.vertical, 10)
        
    }

    private var controls: some View {
        HStack(spacing: 16) {
            
            Button {
                viewModel.toggleConnection()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "power")
                        .font(.headline.weight(.semibold))
                    Text(viewModel.status.isConnected ? "Power Off" : "Power")
                        .font(.headline.weight(.semibold))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(accent_color)
                .clipShape(Capsule())
            }

            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.white)
                Text("Swipe to unlock >>")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.18))
            .clipShape(Capsule())
        }
    }

    private var statsCard: some View {
        HStack (spacing:5){
            statItem(icon: "battery.100", title: "\(viewModel.batteryPercentage)", unit: "%")
            statItem(icon: "bolt.fill", title: "3,72", unit: "kW/100")
            statItem(icon: "bicycle", title: "0", unit: "km")
            statusItem
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.black.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func statItem(icon: String, title: String, unit:String) -> some View {
        VStack(spacing: 8) {
            
            Image(systemName: icon)
                .foregroundStyle(accent_color)
            
            HStack(spacing:4){
                
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                
                VStack{
                    Text(unit)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                }
                
            }
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusItem: some View {
        
        VStack{
            
            Image(systemName:"info.circle")
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(accent_color)
            
            HStack(spacing: 8) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                Text(viewModel.statusLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        
        
    }

    private var statusColor: Color {
        switch viewModel.status {
        case .connected:
            return Color(red: 0.18, green: 0.96, blue: 0.36)
        case .connecting:
            return Color(red: 1.0, green: 0.73, blue: 0.0)
        case .disconnected:
            return Color(red: 1.0, green: 0.23, blue: 0.19)
        case .error:
            return Color(red: 1.0, green: 0.23, blue: 0.19)
        }
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(manager: MQTTClientManager(), settings: MQTTClientViewModel(manager: MQTTClientManager()), loggingSettings: SettingsViewModel(), batteryTopic: "moto/battery"))
}
