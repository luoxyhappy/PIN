//
//  Colors.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

extension Color {
    // MARK: - Primary Colors
    /// 主色调 - 天空蓝
    static let pinPrimary = Color(hex: "4A90D9")
    /// 次要色调 - 梦幻紫
    static let pinSecondary = Color(hex: "7B68EE")
    
    // MARK: - Background Colors
    /// 背景色
    static let pinBackground = Color(hex: "FAFBFC")
    /// 表面色
    static let pinSurface = Color(hex: "FFFFFF")
    /// 深色背景
    static let pinDarkBg = Color(hex: "1A1A2E")
    
    // MARK: - Text Colors
    /// 主要文字色
    static let pinTextPrimary = Color(hex: "1A1A2E")
    /// 次要文字色
    static let pinTextSecondary = Color(hex: "6B7280")
    /// 占位符文字色
    static let pinTextPlaceholder = Color(hex: "9CA3AF")
    
    // MARK: - Accent Colors
    /// 成功色
    static let pinSuccess = Color(hex: "10B981")
    /// 警告色
    static let pinWarning = Color(hex: "F59E0B")
    /// 错误色
    static let pinError = Color(hex: "EF4444")
    
    // MARK: - Pin Marker Colors
    /// 默认钉子颜色
    static let pinMarkerDefault = Color(hex: "FF6B6B")
    /// 已访问钉子颜色
    static let pinMarkerVisited = Color(hex: "4ECDC4")
    /// 钉子高亮色
    static let pinMarkerHighlight = Color(hex: "FFD93D")
    
    // MARK: - Gradient
    /// 主渐变色
    static var pinGradient: LinearGradient {
        LinearGradient(
            colors: [pinPrimary, pinSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Hex Color Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
