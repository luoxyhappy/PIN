//
//  Spacing.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 间距系统
enum PinSpacing {
    /// 4pt - 最小间距
    static let xs: CGFloat = 4
    /// 8pt - 小间距
    static let sm: CGFloat = 8
    /// 16pt - 中等间距
    static let md: CGFloat = 16
    /// 24pt - 大间距
    static let lg: CGFloat = 24
    /// 32pt - 超大间距
    static let xl: CGFloat = 32
    /// 48pt - 最大间距
    static let xxl: CGFloat = 48
}

/// 圆角系统
enum PinCornerRadius {
    /// 4pt - 小圆角
    static let sm: CGFloat = 4
    /// 8pt - 中等圆角
    static let md: CGFloat = 8
    /// 12pt - 大圆角
    static let lg: CGFloat = 12
    /// 16pt - 超大圆角
    static let xl: CGFloat = 16
    /// 完全圆形
    static let full: CGFloat = 9999
}
