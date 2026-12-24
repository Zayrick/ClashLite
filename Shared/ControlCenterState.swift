//
//  ControlCenterState.swift
//  ClashLite
//
//  Created by Zayrick on 11/21/26.
//

import Foundation
import os

/// 主 App 与控制中心扩展通过 App Group 共享的状态：主 App 写入，扩展读取后显示在控制项上
nonisolated enum ControlCenterState {
    /// 带 Team ID 前缀的 App Group，macOS 上无需描述文件
    static let appGroup = "92DWFLY372.com.oxi.ClashLite"

    static let launchKind = "com.oxi.ClashLite.control.launch"
    static let tunKind = "com.oxi.ClashLite.control.tun"
    static let modeKind = "com.oxi.ClashLite.control.mode"

    static let logger = Logger(subsystem: "com.oxi.ClashLite", category: "ControlCenter")

    private static let runningKey = "isRunning"
    private static let tunKey = "isTunEnabled"
    private static let modeKey = "proxyMode"

    private static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    /// 主 App 是否在运行；退出时置为 false
    static var isRunning: Bool { defaults?.bool(forKey: runningKey) ?? false }

    static var isTunEnabled: Bool { defaults?.bool(forKey: tunKey) ?? false }

    static var mode: ProxyMode {
        defaults?.string(forKey: modeKey).flatMap(ProxyMode.init) ?? .rule
    }

    static func publish(isRunning: Bool, isTunEnabled: Bool, mode: ProxyMode) {
        guard let defaults else { return }
        defaults.set(isRunning, forKey: runningKey)
        defaults.set(isTunEnabled, forKey: tunKey)
        defaults.set(mode.rawValue, forKey: modeKey)
    }
}

/// 控制项触发的操作。主 App 与扩展各自实现 perform()：
/// Intent 正常在主 App 进程中执行，直接操作内核；万一在扩展进程中执行，则转交主 App
nonisolated enum ControlRequest: Codable, Equatable {
    case launch
    case setTunEnabled(Bool)
    case setMode(ProxyMode)

    /// 扩展转交请求时发送的 Darwin 通知，请求内容放在 App Group 中
    static let notificationName = "com.oxi.ClashLite.control.request"

    private static let pendingKey = "pendingRequest"

    private static var defaults: UserDefaults? { UserDefaults(suiteName: ControlCenterState.appGroup) }

    func store() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        Self.defaults?.set(data, forKey: Self.pendingKey)
    }

    /// 取出并清除待处理的请求
    static func takePending() -> ControlRequest? {
        guard let defaults, let data = defaults.data(forKey: pendingKey) else { return nil }
        defaults.removeObject(forKey: pendingKey)
        return try? JSONDecoder().decode(ControlRequest.self, from: data)
    }
}
