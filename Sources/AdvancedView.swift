import SwiftUI

struct AdvancedView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Form {
            Section {
                Toggle("自动代理", isOn: $model.autoProxy)
                    .frame(minHeight: 44)
                NavigationLink {
                    RegionNodeListView()
                } label: {
                    LabeledContent("地区节点", value: model.selectedNode.name)
                }
                NavigationLink {
                    WiFiRelayView()
                } label: {
                    LabeledContent("Wi-Fi 中继", value: model.relaySSID)
                }
                NavigationLink {
                    HotspotSettingsView()
                } label: {
                    LabeledContent("热点与双频", value: model.hotspotSSID)
                }
            } header: {
                Text("软路由")
            } footer: {
                Text("在家里用 Wi-Fi 中继，出门用设备流量热点。两种方式都走这里的自动代理设置。")
            }

            Section("设备") {
                LabeledContent("连接状态", value: model.isConnected ? "已连接 F50 Pro" : "未连接")
                LabeledContent("5G 信号", value: "离线")
                LabeledContent("实时下行", value: AppModel.formatSpeed(model.downBytesPerSecond))
                NavigationLink {
                    ConnectedDevicesView()
                } label: {
                    LabeledContent("已连设备", value: "\(model.connectedDevices.count) 台")
                }
            }

            Section("指示灯") {
                HStack(spacing: 12) {
                    Circle().fill(Color.cyan).frame(width: 10, height: 10)
                    Text("Wi-Fi")
                    Spacer()
                    Text("青色常亮").foregroundStyle(.secondary)
                }
                .frame(minHeight: 44)
                HStack(spacing: 12) {
                    Circle().fill(Color.purple).frame(width: 10, height: 10)
                    Text("信号")
                    Spacer()
                    Text("紫色常亮").foregroundStyle(.secondary)
                }
                .frame(minHeight: 44)
            }

            Section("关于") {
                LabeledContent("系统版本", value: "等待连接后读取")
                NavigationLink("使用教程") {
                    TutorialView()
                }
                NavigationLink("开源说明") {
                    OpenSourceView()
                }
            }
        }
        .navigationTitle("高级功能")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TutorialView: View {
    var body: some View {
        List {
            Section {
                tutorialRow(number: "1", title: "连上 F50 Pro 热点", detail: "在手机或电脑的 Wi-Fi 列表里连上 F50 Pro。")
                tutorialRow(number: "2", title: "打开自动代理", detail: "在首页打开自动代理，或到这里的高级功能里打开。")
                tutorialRow(number: "3", title: "选择地区节点", detail: "从地区节点列表里选一个节点，例如 BWG-144-92。")
                tutorialRow(number: "4", title: "在家接上 Wi-Fi 中继", detail: "把上游 Wi-Fi 填成家里的网络，例如 Xiaomi_小宇。之后连 F50 Pro 热点即可，不用再开小火箭。")
                tutorialRow(number: "5", title: "出门用流量热点", detail: "在外面直接连 F50 Pro 热点，访问 X 和 YouTube。")
            } header: {
                Text("按顺序做")
            } footer: {
                Text("原帖说后续会单独做教程。这是按帖子内容先写的简短版本，接入真机后按实际界面更新。")
            }
        }
        .navigationTitle("使用教程")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tutorialRow(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color.blue, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body.weight(.medium))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

struct OpenSourceView: View {
    var body: some View {
        List {
            Section {
                Text("原帖说软件后续会开源。这个页面先留开源说明的位置。")
                Text("当前版本按帖子截图还原界面，速度、节点延迟和已连设备用示例数据表示。接入 F50 Pro 官方接口后，这里改成真实状态。")
            } header: {
                Text("开源说明")
            }
        }
        .navigationTitle("开源说明")
        .navigationBarTitleDisplayMode(.inline)
    }
}
