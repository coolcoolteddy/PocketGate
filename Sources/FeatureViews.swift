import SwiftUI

struct AutoProxyView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Form {
            Section {
                Toggle("自动代理", isOn: $model.autoProxy)
                    .frame(minHeight: 44)
            }

            Section {
                LabeledContent("状态", value: model.autoProxy ? "已开启" : "已关闭")
                LabeledContent("当前节点", value: model.selectedNode.name)
                NavigationLink("选择地区节点") {
                    RegionNodeListView()
                }
            } header: {
                Text("当前设置")
            } footer: {
                Text("打开自动代理后，连上 F50 Pro 就能直接访问 X 和 YouTube。在家里不用再打开小火箭，出门走设备流量热点时同样适用。关闭后恢复普通直连。")
            }
        }
        .navigationTitle("自动代理")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WiFiRelayView: View {
    @EnvironmentObject private var model: AppModel
    @State private var relayPassword = ""
    @State private var showingSavedAlert = false

    var body: some View {
        Form {
            Section {
                Toggle("Wi-Fi 中继", isOn: $model.relayEnabled)
                    .frame(minHeight: 44)
                LabeledContent("状态", value: model.relayEnabled ? "已连接" : "未连接")
            } header: {
                Text("中继")
            } footer: {
                Text("F50 Pro 连上家里或宿舍的 Wi-Fi 后，再把网络转成自己的热点。连上这个热点，就不需要再开小火箭。")
            }

            Section("上游 Wi-Fi") {
                TextField("Wi-Fi 名称", text: $model.relaySSID)
                    .frame(minHeight: 44)
                SecureField("Wi-Fi 密码", text: $relayPassword)
                    .frame(minHeight: 44)
                Picker("频段", selection: $model.relayBand) {
                    Text("2.4 GHz").tag("2.4 GHz")
                    Text("5 GHz").tag("5 GHz")
                }
                .frame(minHeight: 44)
            }

            Section {
                Button("保存设置") {
                    showingSavedAlert = true
                }
                .buttonStyle(.glassProminent)
                .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .navigationTitle("Wi-Fi 中继")
        .navigationBarTitleDisplayMode(.inline)
        .alert("已保存", isPresented: $showingSavedAlert) {
            Button("好", role: .cancel) { }
        } message: {
            Text("Wi-Fi 中继设置已保存。")
        }
    }
}

struct HotspotSettingsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var hotspotPassword = ""
    @State private var showingSavedAlert = false

    var body: some View {
        Form {
            Section {
                Toggle("热点", isOn: $model.hotspotEnabled)
                    .frame(minHeight: 44)
                LabeledContent("热点名称", value: model.hotspotSSID)
            }

            Section {
                TextField("热点名称", text: $model.hotspotSSID)
                    .frame(minHeight: 44)
                SecureField("热点密码", text: $hotspotPassword)
                    .frame(minHeight: 44)
                Toggle("双频", isOn: $model.dualBand)
                    .frame(minHeight: 44)
            } header: {
                Text("热点设置")
            } footer: {
                Text(model.dualBand ? "2.4 GHz 和 5 GHz 同时开放。" : "只开放一个频段。")
            }

            Section {
                Toggle("边连 Wi-Fi 边开热点", isOn: $model.simultaneousHotspot)
                    .frame(minHeight: 44)
            } footer: {
                Text("开启后，F50 Pro 连着 Wi-Fi 中继时，仍可开放自己的热点。")
            }

            Section {
                Button("保存设置") {
                    showingSavedAlert = true
                }
                .buttonStyle(.glassProminent)
                .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .navigationTitle("热点与双频")
        .navigationBarTitleDisplayMode(.inline)
        .alert("已保存", isPresented: $showingSavedAlert) {
            Button("好", role: .cancel) { }
        } message: {
            Text("热点设置已保存。")
        }
    }
}
