//
//  ControlRequest+Extension.swift
//  ClashLiteControls
//
//  Created by Zayrick on 11/21/26.
//

import AppKit
import os

extension ControlRequest {
    /// 扩展有沙盒，无法直接操作内核：把请求存入 App Group 后通知主 App，主 App 未运行时先拉起它
    func perform() async {
        ControlCenterState.logger.notice("Forwarding request from extension: \(String(describing: self), privacy: .public)")
        store()

        // 扩展位于 ClashLite.app/Contents/PlugIns/ 中
        let appURL = Bundle.main.bundleURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let bundleID = Bundle(url: appURL)?.bundleIdentifier ?? "com.oxi.ClashLite"

        if NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = false
            _ = try? await NSWorkspace.shared.openApplication(at: appURL, configuration: configuration)
        } else {
            CFNotificationCenterPostNotification(
                CFNotificationCenterGetDarwinNotifyCenter(),
                CFNotificationName(ControlRequest.notificationName as CFString),
                nil,
                nil,
                true
            )
        }
    }
}
