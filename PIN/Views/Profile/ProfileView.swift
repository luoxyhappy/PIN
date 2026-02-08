//
//  ProfileView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 个人主页视图
struct ProfileView: View {
    @EnvironmentObject var pinRepository: SharedPinRepository
    @State private var user = User.mock
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PinSpacing.lg) {
                    // 用户信息卡片
                    userInfoCard
                    
                    // 统计信息
                    statsSection
                    
                    // 钉子列表
                    pinsSection
                }
                .padding(PinSpacing.md)
            }
            .background(Color.pinBackground)
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundColor(.pinTextSecondary)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
    
    // MARK: - User Info Card
    private var userInfoCard: some View {
        VStack(spacing: PinSpacing.md) {
            // 头像
            Circle()
                .fill(Color.pinGradient)
                .frame(width: 80, height: 80)
                .overlay {
                    if let avatarURL = user.avatarURL {
                        AsyncImage(url: URL(string: avatarURL)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Text(String(user.username.prefix(1)))
                                .font(.pinTitle)
                                .foregroundColor(.white)
                        }
                        .clipShape(Circle())
                    } else {
                        Text(String(user.username.prefix(1)))
                            .font(.pinTitle)
                            .foregroundColor(.white)
                    }
                }
            
            // 用户名
            Text(user.username)
                .font(.pinHeadline)
                .foregroundColor(.pinTextPrimary)
            
            // 简介
            if let bio = user.bio {
                Text(bio)
                    .font(.pinBody)
                    .foregroundColor(.pinTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            // 编辑按钮
            Button {
                // TODO: 编辑个人资料
            } label: {
                Text("编辑资料")
                    .font(.pinButtonSmall)
                    .foregroundColor(.pinPrimary)
                    .padding(.horizontal, PinSpacing.md)
                    .padding(.vertical, PinSpacing.sm)
                    .background(Color.pinPrimary.opacity(0.1))
                    .cornerRadius(PinCornerRadius.full)
            }
        }
        .padding(PinSpacing.lg)
        .frame(maxWidth: .infinity)
        .background(Color.pinSurface)
        .cornerRadius(PinCornerRadius.xl)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 0) {
            StatBlock(value: "\(pinRepository.pins.count)", label: "钉子")
            
            Divider()
                .frame(height: 40)
            
            StatBlock(value: "\(Set(pinRepository.pins.map { Int($0.longitude / 30) }).count)", label: "地区")
            
            Divider()
                .frame(height: 40)
            
            StatBlock(value: "\(pinRepository.pins.flatMap { $0.records }.count)", label: "记录")
        }
        .padding(PinSpacing.md)
        .background(Color.pinSurface)
        .cornerRadius(PinCornerRadius.lg)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    // MARK: - Pins Section
    private var pinsSection: some View {
        VStack(alignment: .leading, spacing: PinSpacing.md) {
            HStack {
                Text("我的钉子")
                    .font(.pinSubheadline)
                    .foregroundColor(.pinTextPrimary)
                
                Spacer()
                
                Button {
                    // TODO: 查看全部
                } label: {
                    Text("查看全部")
                        .font(.pinCaption)
                        .foregroundColor(.pinPrimary)
                }
            }
            
            // 钉子网格
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: PinSpacing.md),
                GridItem(.flexible(), spacing: PinSpacing.md)
            ], spacing: PinSpacing.md) {
                ForEach(pinRepository.pins) { pin in
                    PinGridItem(pin: pin)
                }
            }
        }
    }
}

// MARK: - Stat Block
private struct StatBlock: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: PinSpacing.xs) {
            Text(value)
                .font(.pinHeadline)
                .foregroundColor(.pinPrimary)
            
            Text(label)
                .font(.pinCaption)
                .foregroundColor(.pinTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pin Grid Item
struct PinGridItem: View {
    let pin: Pin
    
    var body: some View {
        VStack(alignment: .leading, spacing: PinSpacing.sm) {
            // 图片或渐变背景
            ZStack {
                if let imageUrl = pin.latestRecord?.allImages.first {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        gradientPlaceholder
                    }
                } else {
                    gradientPlaceholder
                }
            }
            .frame(height: 100)
            .cornerRadius(PinCornerRadius.md)
            .overlay(alignment: .topTrailing) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundColor(.pinMarkerDefault)
                    .padding(PinSpacing.xs)
            }
            
            // 地点名称
            Text(pin.placeName)
                .font(.pinBodyBold)
                .foregroundColor(.pinTextPrimary)
                .lineLimit(1)
            
            // 记录数
            Text("\(pin.recordCount)条记录")
                .font(.pinSmall)
                .foregroundColor(.pinTextSecondary)
        }
        .padding(PinSpacing.sm)
        .background(Color.pinSurface)
        .cornerRadius(PinCornerRadius.lg)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
    }
    
    private var gradientPlaceholder: some View {
        LinearGradient(
            colors: [.pinPrimary.opacity(0.7), .pinSecondary.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            Image(systemName: "photo")
                .foregroundColor(.white.opacity(0.5))
        }
    }
}

#Preview {
    ProfileView()
}
