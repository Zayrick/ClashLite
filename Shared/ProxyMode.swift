//
//  ProxyMode.swift
//  ClashLite
//
//  Created by Zayrick on 10/11/26.
//

import AppIntents

/// 主 App 与控制中心扩展共用
nonisolated enum ProxyMode: String, CaseIterable, Identifiable, Codable {
    case rule
    case global
    case direct

    var id: Self { self }

    var title: String {
        switch self {
        case .rule: String(localized: "Rule")
        case .global: String(localized: "Global")
        case .direct: String(localized: "Direct")
        }
    }

    var symbolName: String {
        switch self {
        case .rule: "arrow.triangle.branch"
        case .global: "globe"
        case .direct: "arrow.right"
        }
    }
}

/// 控制中心添加“代理模式”控制项时供用户选择
nonisolated extension ProxyMode: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Proxy Mode"

    static let caseDisplayRepresentations: [ProxyMode: DisplayRepresentation] = [
        .rule: "Rule",
        .global: "Global",
        .direct: "Direct",
    ]
}
