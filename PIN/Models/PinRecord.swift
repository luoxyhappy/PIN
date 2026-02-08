//
//  PinRecord.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation

/// 钉子记录模型
struct PinRecord: Identifiable, Codable, Equatable {
    /// 记录唯一ID
    let id: UUID
    /// 所属钉子ID
    let pinId: UUID
    /// 文字内容
    var content: String?
    /// 图片URL列表
    var imageURLs: [String]
    /// 本地图片路径（离线时使用）
    var localImagePaths: [String]
    /// 是否已同步
    var isSynced: Bool
    /// 创建时间
    let createdAt: Date
    /// 更新时间
    var updatedAt: Date
    
    /// 是否有内容
    var hasContent: Bool {
        (content != nil && !content!.isEmpty) || !imageURLs.isEmpty || !localImagePaths.isEmpty
    }
    
    /// 所有图片（优先使用远程URL）
    var allImages: [String] {
        imageURLs.isEmpty ? localImagePaths : imageURLs
    }
    
    /// 图片数量
    var imageCount: Int {
        allImages.count
    }
    
    init(
        id: UUID = UUID(),
        pinId: UUID,
        content: String? = nil,
        imageURLs: [String] = [],
        localImagePaths: [String] = [],
        isSynced: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.pinId = pinId
        self.content = content
        self.imageURLs = imageURLs
        self.localImagePaths = localImagePaths
        self.isSynced = isSynced
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Mock Data
extension PinRecord {
    static let mockFirst = PinRecord(
        pinId: UUID(),
        content: "第一次来到这里，太美了！",
        imageURLs: ["https://example.com/image1.jpg", "https://example.com/image2.jpg"],
        createdAt: Date().addingTimeInterval(-86400 * 30)  // 30天前
    )
    
    static let mockSecond = PinRecord(
        pinId: UUID(),
        content: "二次来访，夜景太美了！和朋友一起来的，留下了很多美好的回忆。",
        imageURLs: ["https://example.com/image3.jpg", "https://example.com/image4.jpg", "https://example.com/image5.jpg"],
        createdAt: Date().addingTimeInterval(-86400 * 7)  // 7天前
    )
}
