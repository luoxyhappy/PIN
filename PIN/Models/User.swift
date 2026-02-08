//
//  User.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation

/// 用户模型
struct User: Identifiable, Codable, Equatable {
    /// 用户唯一ID
    let id: UUID
    /// 邮箱
    var email: String
    /// 用户名
    var username: String
    /// 头像URL
    var avatarURL: String?
    /// 个人简介
    var bio: String?
    /// 创建时间
    let createdAt: Date
    /// 更新时间
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        email: String,
        username: String,
        avatarURL: String? = nil,
        bio: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.username = username
        self.avatarURL = avatarURL
        self.bio = bio
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Mock Data
extension User {
    static let mock = User(
        email: "demo@pinapp.com",
        username: "旅行者小明",
        avatarURL: nil,
        bio: "热爱旅行，记录每一个足迹 🌍"
    )
}
