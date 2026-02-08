//
//  Pin.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
import CoreLocation

/// 钉子隐私级别
enum PinPrivacy: Int, Codable, CaseIterable {
    /// 公开可见
    case publicVisible = 0
    /// 仅好友可见
    case friendsOnly = 1
    /// 仅自己可见
    case privateOnly = 2
    
    var title: String {
        switch self {
        case .publicVisible: return "公开"
        case .friendsOnly: return "仅好友"
        case .privateOnly: return "私密"
        }
    }
    
    var icon: String {
        switch self {
        case .publicVisible: return "globe"
        case .friendsOnly: return "person.2.fill"
        case .privateOnly: return "lock.fill"
        }
    }
}

/// 钉子模型
struct Pin: Identifiable, Codable, Equatable {
    /// 钉子唯一ID
    let id: UUID
    /// 所属用户ID
    let userId: UUID
    /// 纬度
    var latitude: Double
    /// 经度
    var longitude: Double
    /// 地点名称
    var placeName: String
    /// 隐私设置
    var privacy: PinPrivacy
    /// 是否已同步
    var isSynced: Bool
    /// 创建时间
    let createdAt: Date
    /// 更新时间
    var updatedAt: Date
    /// 记录列表
    var records: [PinRecord]
    
    /// 坐标
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// 最新记录
    var latestRecord: PinRecord? {
        records.sorted { $0.createdAt > $1.createdAt }.first
    }
    
    /// 记录数量
    var recordCount: Int {
        records.count
    }
    
    /// 首次打卡日期
    var firstVisitDate: Date {
        records.map { $0.createdAt }.min() ?? createdAt
    }
    
    init(
        id: UUID = UUID(),
        userId: UUID,
        latitude: Double,
        longitude: Double,
        placeName: String,
        privacy: PinPrivacy = .publicVisible,
        isSynced: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        records: [PinRecord] = []
    ) {
        self.id = id
        self.userId = userId
        self.latitude = latitude
        self.longitude = longitude
        self.placeName = placeName
        self.privacy = privacy
        self.isSynced = isSynced
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.records = records
    }
}

// MARK: - Mock Data
extension Pin {
    static let mockTokyo = Pin(
        userId: User.mock.id,
        latitude: 35.6586,
        longitude: 139.7454,
        placeName: "东京塔",
        privacy: .publicVisible,
        records: [PinRecord.mockFirst, PinRecord.mockSecond]
    )
    
    static let mockParis = Pin(
        userId: User.mock.id,
        latitude: 48.8584,
        longitude: 2.2945,
        placeName: "埃菲尔铁塔",
        privacy: .publicVisible,
        records: [PinRecord.mockFirst]
    )
    
    static let mockNewYork = Pin(
        userId: User.mock.id,
        latitude: 40.6892,
        longitude: -74.0445,
        placeName: "自由女神像",
        privacy: .friendsOnly,
        records: []
    )
    
    static let mockShanghai = Pin(
        userId: User.mock.id,
        latitude: 31.2397,
        longitude: 121.4998,
        placeName: "东方明珠",
        privacy: .publicVisible,
        records: [PinRecord.mockFirst]
    )
    
    static let mockPins: [Pin] = [mockTokyo, mockParis, mockNewYork, mockShanghai]
}
