import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("首页", systemImage: "house") {
                HomeView()
            }
            Tab("节点", systemImage: "globe") {
                NavigationStack {
                    RegionNodeListView()
                }
            }
            Tab("设备", systemImage: "antenna.radiowaves.left.and.right") {
                NavigationStack {
                    ConnectedDevicesView()
                }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppModel())
}
