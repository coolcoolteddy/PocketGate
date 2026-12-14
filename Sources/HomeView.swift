import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    DeviceHeroView()
                    StatusSummaryView()
                    StatsCardView()
                    FeatureGridView()
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollEdgeEffectStyle(.soft, for: .top)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    connectionMenu
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AdvancedView()
                    } label: {
                        Label("高级功能", systemImage: "slider.horizontal.3")
                    }
                    .buttonStyle(.glass)
                }
            }
        }
    }

    private var connectionMenu: some View {
        Menu {
            Button {
                model.isConnected = true
            } label: {
                Label("F50 Pro", systemImage: model.isConnected ? "checkmark" : "wifi")
            }
            Divider()
            Button(model.isConnected ? "断开连接" : "连接 F50 Pro") {
                model.isConnected.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(model.isConnected ? Color.green : Color.secondary)
                    .frame(width: 9, height: 9)
                Text(model.isConnected ? "已连 F50 Pro" : "未连接")
                    .font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .interactiveGlassCapsule(reduceTransparency: reduceTransparency)
        }
        .accessibilityLabel(model.isConnected ? "已连接 F50 Pro" : "未连接 F50 Pro")
    }
}

struct DeviceHeroView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1.5)
                .frame(width: 240, height: 172)

            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Image(systemName: "wifi")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.cyan)
                    Image(systemName: "cellularbars")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.purple)
                    Spacer()
                    Text("5G")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red, in: Capsule())
                }
                .padding(.horizontal, 16)
                .frame(height: 42)
                .background(Color.black, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.top, 12)
                .padding(.horizontal, 12)

                Spacer()

                Text("N")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.secondary)
                    .frame(width: 34, height: 34)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))

                Spacer()
            }
            .frame(width: 208, height: 140)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.14), radius: 14, y: 8)
        }
        .frame(height: 190)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("F50 Pro 设备示意图。Wi-Fi 指示灯为青色常亮。信号指示灯为紫色常亮。")
    }
}

struct StatusSummaryView: View {
    @EnvironmentObject private var model: AppModel

    private var headline: String {
        if model.relayEnabled && model.autoProxy {
            return "Wi-Fi 中继 · 自动代理已开"
        }
        if model.relayEnabled {
            return "Wi-Fi 中继已开 · 自动代理关闭"
        }
        if model.autoProxy {
            return "自动代理已开 · Wi-Fi 中继关闭"
        }
        return "Wi-Fi 中继和自动代理未开启"
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(headline)
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                legendDot(color: .cyan, text: "Wi-Fi 青色常亮")
                legendDot(color: .purple, text: "信号 紫色常亮")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
        }
    }
}

struct StatsCardView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(spacing: 0) {
            stat(value: AppModel.formatSpeed(model.downBytesPerSecond), label: "实时下行")
            Divider()
            stat(value: "离线", label: "5G 信号")
            Divider()
            NavigationLink {
                ConnectedDevicesView()
            } label: {
                stat(value: "\(model.connectedDevices.count) 台", label: "已连设备")
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func stat(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .lineLimit(1)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
    }
}

struct FeatureGridView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        GlassEffectContainer(spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                featureCard(
                    destination: AnyView(AutoProxyView()),
                    title: "自动代理",
                    subtitle: model.autoProxy ? "已开启 · 免小火箭" : "已关闭",
                    systemImage: "shield.fill",
                    iconBackground: Color.pink,
                    tint: model.autoProxy ? Color.pink.opacity(0.32) : nil,
                    showsStatusDot: model.autoProxy
                )
                featureCard(
                    destination: AnyView(RegionNodeListView()),
                    title: "地区节点",
                    subtitle: model.selectedNode.name,
                    systemImage: "globe",
                    iconBackground: Color.blue,
                    tint: nil,
                    showsStatusDot: false
                )
                featureCard(
                    destination: AnyView(WiFiRelayView()),
                    title: "Wi-Fi 中继",
                    subtitle: model.relaySSID,
                    systemImage: "wifi",
                    iconBackground: Color.teal,
                    tint: nil,
                    showsStatusDot: false
                )
                featureCard(
                    destination: AnyView(HotspotSettingsView()),
                    title: "热点与双频",
                    subtitle: model.hotspotSSID,
                    systemImage: "personalhotspot",
                    iconBackground: Color.orange,
                    tint: nil,
                    showsStatusDot: false
                )
            }
        }
    }

    private func featureCard(destination: AnyView, title: String, subtitle: String, systemImage: String, iconBackground: Color, tint: Color?, showsStatusDot: Bool) -> some View {
        NavigationLink {
            destination
        } label: {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(iconBackground, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                if showsStatusDot {
                    Circle()
                        .fill(Color.pink)
                        .frame(width: 8, height: 8)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(14)
            .frame(minHeight: 72)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .interactiveGlassCard(tint: tint, reduceTransparency: reduceTransparency)
        .accessibilityLabel("\(title)，\(subtitle)")
    }
}

#Preview {
    HomeView()
        .environmentObject(AppModel())
}
