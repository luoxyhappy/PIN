//
//  Animations.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

extension Animation {
    // MARK: - Standard Animations
    /// 弹性动画
    static let pinSpring = Animation.spring(response: 0.4, dampingFraction: 0.7)
    /// 淡出动画
    static let pinEaseOut = Animation.easeOut(duration: 0.3)
    /// 弹跳动画
    static let pinBounce = Animation.interpolatingSpring(stiffness: 200, damping: 15)
    
    // MARK: - Globe Animations
    /// 地球自转动画
    static let globeRotation = Animation.linear(duration: 60).repeatForever(autoreverses: false)
    /// 钉子掉落动画
    static let pinDrop = Animation.spring(response: 0.6, dampingFraction: 0.6)
    /// 钉子高亮动画
    static let pinHighlight = Animation.easeInOut(duration: 0.3)
    
    // MARK: - Page Transitions
    /// 页面过渡动画
    static let pageTransition = Animation.easeInOut(duration: 0.25)
    /// 模态弹出动画
    static let modalPresent = Animation.spring(response: 0.35, dampingFraction: 0.85)
}

// MARK: - View Transitions
extension AnyTransition {
    /// 缩放加淡入淡出
    static var pinScale: AnyTransition {
        .scale(scale: 0.8).combined(with: .opacity)
    }
    
    /// 从底部滑入
    static var pinSlideUp: AnyTransition {
        .move(edge: .bottom).combined(with: .opacity)
    }
    
    /// 钉子出现动画
    static var pinAppear: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0).combined(with: .opacity),
            removal: .scale(scale: 0.5).combined(with: .opacity)
        )
    }
}
