//
//  ControlBridge.swift
//  ClashLite
//
//  Created by Zayrick on 11/21/26.
//

import AppKit
import os
import WidgetKit

/// 把控制中心的操作接到内核，并在 TUN、代理模式变化时刷新控制项；控制项需要 macOS 26
enum ControlBridge {
    private static weak var core: CoreManager?

    static func attach(_ core: CoreManager) {
        guard #available(macOS 26.0, *) else { return }
        self.core = core
        publish()

        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { _ in
            MainActor.assumeIsolated {
                publish(isRunning: false)
            }
        }

        // 扩展转交的请求；回调在注册所在的主线程运行循环上触发
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            nil,
            { _, _, _, _, _ in
                Task { @MainActor in ControlBridge.handlePending() }
            },
            ControlRequest.notificationName as CFString,
            nil,
            .deliverImmediately
        )
        // 扩展拉起 App 时请求已提前存好
        handlePending()
    }

    /// 内核的 TUN 或代理模式变化后调用
    static func publish(isRunning: Bool = true) {
        guard #available(macOS 26.0, *), let core else { return }
        ControlCenterState.publish(isRunning: isRunning, isTunEnabled: core.isTunEnabled, mode: core.mode)
        ControlCenter.shared.reloadAllControls()
    }

    static func handle(_ request: ControlRequest) {
        guard let core else {
            // 还没初始化完，等 attach 时处理
            request.store()
            return
        }
        switch request {
        case .launch:
            break
        case .setTunEnabled(let enabled):
            core.setTunEnabled(enabled)
        case .setMode(let mode):
            core.mode = mode
        }
        // 状态未变化时也要刷新，让控制项回到实际状态
        publish()
    }

    private static func handlePending() {
        guard let request = ControlRequest.takePending() else { return }
        ControlCenterState.logger.notice("Handling request forwarded by extension: \(String(describing: request), privacy: .public)")
        handle(request)
    }
}

extension ControlRequest {
    /// 系统在主 App 进程中执行 Intent 时走这里
    func perform() async {
        ControlCenterState.logger.notice("Handling request in app process: \(String(describing: self), privacy: .public)")
        ControlBridge.handle(self)
    }
}
