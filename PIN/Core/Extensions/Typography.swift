//
//  Typography.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

extension Font {
    // MARK: - Headlines
    /// 大标题
    static let pinTitle = Font.system(size: 28, weight: .bold, design: .rounded)
    /// 标题
    static let pinHeadline = Font.system(size: 22, weight: .semibold, design: .rounded)
    /// 副标题
    static let pinSubheadline = Font.system(size: 18, weight: .medium)
    
    // MARK: - Body
    /// 正文
    static let pinBody = Font.system(size: 16, weight: .regular)
    /// 正文加粗
    static let pinBodyBold = Font.system(size: 16, weight: .semibold)
    
    // MARK: - Caption
    /// 说明文字
    static let pinCaption = Font.system(size: 14, weight: .regular)
    /// 小型文字
    static let pinSmall = Font.system(size: 12, weight: .regular)
    
    // MARK: - Button
    /// 按钮文字
    static let pinButton = Font.system(size: 16, weight: .semibold)
    /// 小按钮文字
    static let pinButtonSmall = Font.system(size: 14, weight: .medium)
}
