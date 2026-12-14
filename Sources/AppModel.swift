import Foundation
import SwiftUI

struct RegionNode: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let latencyMilliseconds: Int
}

struct ConnectedDevice: Identifiable {
    let id = UUID()
    let name: String
    let systemImage: String
    let address: String
}

@MainActor
final class AppModel: ObservableObject {
    @Published var isConnected = true {
        didSet { UserDefaults.standard.set(isConnected, forKey: "isConnected") }
    }
    @Published var autoProxy = true {
        didSet { UserDefaults.standard.set(autoProxy, forKey: "autoProxy") }
    }
    @Published var selectedNodeID: String = "BWG-144-92" {
        didSet { UserDefaults.standard.set(selectedNodeID, forKey: "selectedNodeID") }
    }
    @Published var relaySSID = "Xiaomi_小宇" {
        didSet { UserDefaults.standard.set(relaySSID, forKey: "relaySSID") }
    }
    @Published var relayBand = "5 GHz" {
        didSet { UserDefaults.standard.set(relayBand, forKey: "relayBand") }
    }
    @Published var relayEnabled = true {
        didSet { UserDefaults.standard.set(relayEnabled, forKey: "relayEnabled") }
    }
    @Published var hotspotSSID = "F50Pro-Open" {
        didSet { UserDefaults.standard.set(hotspotSSID, forKey: "hotspotSSID") }
    }
    @Published var hotspotEnabled = true {
        didSet { UserDefaults.standard.set(hotspotEnabled, forKey: "hotspotEnabled") }
    }
    @Published var dualBand = true {
        didSet { UserDefaults.standard.set(dualBand, forKey: "dualBand") }
    }
    @Published var simultaneousHotspot = true {
        didSet { UserDefaults.standard.set(simultaneousHotspot, forKey: "simultaneousHotspot") }
    }
    @Published var downBytesPerSecond: Double = 0

    let nodes: [RegionNode] = [
        RegionNode(id: "BWG-144-92", name: "BWG-144-92", detail: "美国西部", latencyMilliseconds: 128),
        RegionNode(id: "HK-01", name: "HK-01", detail: "香港", latencyMilliseconds: 32),
        RegionNode(id: "TYO-02", name: "TYO-02", detail: "日本 东京", latencyMilliseconds: 68),
        RegionNode(id: "SIN-01", name: "SIN-01", detail: "新加坡", latencyMilliseconds: 95),
        RegionNode(id: "FRA-01", name: "FRA-01", detail: "德国 法兰克福", latencyMilliseconds: 180)
    ]

    let connectedDevices: [ConnectedDevice] = [
        ConnectedDevice(name: "我的手机", systemImage: "iphone", address: "192.168.8.101"),
        ConnectedDevice(name: "笔记本电脑", systemImage: "macbook", address: "192.168.8.102"),
        ConnectedDevice(name: "平板电脑", systemImage: "ipad", address: "192.168.8.103"),
        ConnectedDevice(name: "访客手机", systemImage: "iphone", address: "192.168.8.104")
    ]

    var selectedNode: RegionNode {
        nodes.first { $0.id == selectedNodeID } ?? nodes[0]
    }

    private var trafficSamples: [Double] = [0, 18_432, 0, 65_536, 245_760, 12_288, 0]
    private var trafficIndex = 0

    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "isConnected") != nil { isConnected = defaults.bool(forKey: "isConnected") }
        if defaults.object(forKey: "autoProxy") != nil { autoProxy = defaults.bool(forKey: "autoProxy") }
        if let value = defaults.string(forKey: "selectedNodeID") { selectedNodeID = value }
        if let value = defaults.string(forKey: "relaySSID") { relaySSID = value }
        if let value = defaults.string(forKey: "relayBand") { relayBand = value }
        if defaults.object(forKey: "relayEnabled") != nil { relayEnabled = defaults.bool(forKey: "relayEnabled") }
        if let value = defaults.string(forKey: "hotspotSSID") { hotspotSSID = value }
        if defaults.object(forKey: "hotspotEnabled") != nil { hotspotEnabled = defaults.bool(forKey: "hotspotEnabled") }
        if defaults.object(forKey: "dualBand") != nil { dualBand = defaults.bool(forKey: "dualBand") }
        if defaults.object(forKey: "simultaneousHotspot") != nil { simultaneousHotspot = defaults.bool(forKey: "simultaneousHotspot") }

        Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                self?.advanceTraffic()
            }
        }
    }

    private func advanceTraffic() {
        guard isConnected else {
            downBytesPerSecond = 0
            return
        }
        trafficIndex = (trafficIndex + 1) % trafficSamples.count
        downBytesPerSecond = trafficSamples[trafficIndex]
    }

    static func formatSpeed(_ bytesPerSecond: Double) -> String {
        if bytesPerSecond < 1_024 {
            return String(format: "%.0f B/s", bytesPerSecond)
        }
        if bytesPerSecond < 1_024 * 1_024 {
            return String(format: "%.0f KB/s", bytesPerSecond / 1_024)
        }
        return String(format: "%.1f MB/s", bytesPerSecond / (1_024 * 1_024))
    }
}
