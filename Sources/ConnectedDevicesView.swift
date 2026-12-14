import SwiftUI

struct ConnectedDevicesView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        List {
            Section {
                ForEach(model.connectedDevices) { device in
                    HStack(spacing: 12) {
                        Image(systemName: device.systemImage)
                            .font(.system(size: 18))
                            .foregroundStyle(.primary)
                            .frame(width: 32, height: 32)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(device.name)
                                .font(.body)
                            Text(device.address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(minHeight: 44)
                }
            } header: {
                Text("已连设备")
            } footer: {
                Text("共 \(model.connectedDevices.count) 台设备连着 F50 Pro 热点。要断开某台设备，请到那台设备的 Wi-Fi 设置里断开。")
            }

            Section("指示灯") {
                indicatorRow(color: .cyan, title: "Wi-Fi", value: "青色常亮")
                indicatorRow(color: .purple, title: "信号", value: "紫色常亮")
                HStack(spacing: 12) {
                    Text("5G")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Color.red, in: Circle())
                    Text("5G 信号")
                    Spacer()
                    Text("离线")
                        .foregroundStyle(.secondary)
                }
                .frame(minHeight: 44)
            }
        }
        .navigationTitle("设备")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func indicatorRow(color: Color, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .frame(width: 32, height: 32)
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
}
