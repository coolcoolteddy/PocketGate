import SwiftUI

struct RegionNodeListView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        List {
            Section {
                ForEach(model.nodes) { node in
                    Button {
                        model.selectedNodeID = node.id
                        model.autoProxy = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "globe")
                                .foregroundStyle(.blue)
                                .frame(width: 28, height: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(node.name)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(node.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(node.latencyMilliseconds) 毫秒")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            if model.selectedNodeID == node.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityLabel("选择节点 \(node.name)，\(node.detail)，延迟 \(node.latencyMilliseconds) 毫秒")
                    .accessibilityAddTraits(model.selectedNodeID == node.id ? [.isSelected] : [])
                }
            } footer: {
                Text("选择节点后，自动代理打开。当前节点：\(model.selectedNode.name)。")
            }
        }
        .navigationTitle("地区节点")
        .navigationBarTitleDisplayMode(.inline)
    }
}
