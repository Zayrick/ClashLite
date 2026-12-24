//
//  ClashLiteControls.swift
//  ClashLiteControls
//
//  Created by Zayrick on 11/21/26.
//

import AppIntents
import SwiftUI
import WidgetKit

@main
struct ClashLiteControls: WidgetBundle {
    var body: some Widget {
        LaunchControl()
        TunControl()
        ProxyModeControl()
    }
}

/// 启动 ClashLite；内核随 App 启动
struct LaunchControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: ControlCenterState.launchKind, provider: RunningProvider()) { isRunning in
            ControlWidgetButton(action: LaunchClashLiteIntent()) {
                Label {
                    Text(verbatim: "ClashLite")
                    Text(isRunning ? "Running" : "Not Running")
                } icon: {
                    Image(systemName: "cat")
                }
            }
        }
        .displayName("Launch ClashLite")
        .description("Launch ClashLite and start the core.")
    }

    struct RunningProvider: ControlValueProvider {
        let previewValue = false

        func currentValue() async throws -> Bool {
            ControlCenterState.isRunning
        }
    }
}

/// TUN 模式开关，App 未运行时显示为关闭
struct TunControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: ControlCenterState.tunKind, provider: TunProvider()) { isOn in
            ControlWidgetToggle("TUN Mode", isOn: isOn, action: SetTunEnabledIntent()) { isOn in
                Label(isOn ? "On" : "Off", systemImage: isOn ? "network.badge.shield.half.filled" : "network")
            }
        }
        .displayName("TUN Mode")
        .description("Turn ClashLite's TUN mode on or off.")
    }

    struct TunProvider: ControlValueProvider {
        let previewValue = false

        func currentValue() async throws -> Bool {
            ControlCenterState.isRunning && ControlCenterState.isTunEnabled
        }
    }
}

/// 切换到添加时选定的代理模式
struct ProxyModeControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        AppIntentControlConfiguration(kind: ControlCenterState.modeKind, provider: ModeProvider()) { value in
            ControlWidgetButton(action: SetProxyModeIntent(mode: value.mode)) {
                Label {
                    Text(value.mode.title)
                    Text(value.isCurrent ? "Current Mode" : "Switch Mode")
                } icon: {
                    Image(systemName: value.mode.symbolName)
                }
            }
        }
        .displayName("Proxy Mode")
        .description("Switch ClashLite to the chosen proxy mode.")
        .promptsForUserConfiguration()
    }

    struct Value {
        var mode: ProxyMode
        var isCurrent: Bool
    }

    struct ModeProvider: AppIntentControlValueProvider {
        func previewValue(configuration: ProxyModeControlConfiguration) -> Value {
            Value(mode: configuration.mode, isCurrent: false)
        }

        func currentValue(configuration: ProxyModeControlConfiguration) async throws -> Value {
            let isCurrent = ControlCenterState.isRunning && ControlCenterState.mode == configuration.mode
            return Value(mode: configuration.mode, isCurrent: isCurrent)
        }
    }
}
