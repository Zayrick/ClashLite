//
//  ControlIntents.swift
//  ClashLite
//
//  Created by Zayrick on 11/21/26.
//

import AppIntents

// 这些 Intent 同时编入主 App 与控制中心扩展，系统会在主 App 进程中执行它们

@available(macOS 26.0, *)
struct LaunchClashLiteIntent: AppIntent {
    static let title: LocalizedStringResource = "Launch ClashLite"
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground

    func perform() async throws -> some IntentResult {
        await ControlRequest.launch.perform()
        return .result()
    }
}

@available(macOS 26.0, *)
struct SetTunEnabledIntent: SetValueIntent {
    static let title: LocalizedStringResource = "TUN Mode"
    static let isDiscoverable = false

    @Parameter(title: "TUN Mode")
    var value: Bool

    func perform() async throws -> some IntentResult {
        await ControlRequest.setTunEnabled(value).perform()
        return .result()
    }
}

@available(macOS 26.0, *)
struct SetProxyModeIntent: AppIntent {
    static let title: LocalizedStringResource = "Switch Proxy Mode"
    static let isDiscoverable = false

    @Parameter(title: "Proxy Mode")
    var mode: ProxyMode

    init() {}

    init(mode: ProxyMode) {
        self.mode = mode
    }

    func perform() async throws -> some IntentResult {
        await ControlRequest.setMode(mode).perform()
        return .result()
    }
}

/// 添加“代理模式”控制项时选择要切换到的模式
@available(macOS 26.0, *)
struct ProxyModeControlConfiguration: ControlConfigurationIntent {
    static let title: LocalizedStringResource = "Proxy Mode"
    static let isDiscoverable = false

    @Parameter(title: "Proxy Mode", default: .global)
    var mode: ProxyMode
}
