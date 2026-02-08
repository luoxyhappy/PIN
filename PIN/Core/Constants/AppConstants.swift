//
//  AppConstants.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation

/// 应用全局常量
enum AppConstants {
    /// App名称
    static let appName = "钉子PIN"
    
    /// App版本
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    
    /// Build版本
    static let buildVersion = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    
    /// API相关
    enum API {
        static let baseURL = "https://api.pinapp.com"
        static let version = "v1"
        static let timeout: TimeInterval = 30
    }
    
    /// 存储相关
    enum Storage {
        static let maxImageSize: Int = 10 * 1024 * 1024  // 10MB
        static let maxImagesPerRecord: Int = 9
        static let thumbnailSize: CGFloat = 200
    }
    
    /// 地球仪相关
    enum Globe {
        static let earthRadius: Float = 1.0
        static let cameraDistance: Float = 3.0
        static let minZoom: Float = 1.5
        static let maxZoom: Float = 10.0
        static let rotationSpeed: Float = 0.01
    }
    
    /// 钉子相关
    enum Pin {
        static let markerSize: Float = 0.03
        static let markerHeight: Float = 0.08
    }
}
