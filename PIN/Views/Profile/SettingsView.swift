//
//  SettingsView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 设置视图
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var notificationsEnabled = true
    @State private var locationEnabled = true
    @State private var autoSync = true
    
    var body: some View {
        NavigationStack {
            List {
                // 账户部分
                Section("账户") {
                    NavigationLink {
                        Text("编辑个人资料")
                    } label: {
                        SettingsRow(icon: "person.fill", title: "个人资料", color: .pinPrimary)
                    }
                    
                    NavigationLink {
                        Text("隐私设置")
                    } label: {
                        SettingsRow(icon: "lock.fill", title: "隐私设置", color: .pinSecondary)
                    }
                }
                
                // 通用设置
                Section("通用") {
                    Toggle(isOn: $notificationsEnabled) {
                        SettingsRow(icon: "bell.fill", title: "推送通知", color: .orange)
                    }
                    
                    Toggle(isOn: $locationEnabled) {
                        SettingsRow(icon: "location.fill", title: "位置服务", color: .pinSuccess)
                    }
                    
                    Toggle(isOn: $autoSync) {
                        SettingsRow(icon: "arrow.triangle.2.circlepath", title: "自动同步", color: .pinPrimary)
                    }
                }
                
                // 数据与存储
                Section("数据与存储") {
                    NavigationLink {
                        Text("存储空间管理")
                    } label: {
                        SettingsRow(icon: "externaldrive.fill", title: "存储空间", color: .gray)
                    }
                    
                    NavigationLink {
                        Text("导出数据")
                    } label: {
                        SettingsRow(icon: "square.and.arrow.up.fill", title: "导出数据", color: .blue)
                    }
                }
                
                // 关于
                Section("关于") {
                    NavigationLink {
                        Text("帮助与反馈")
                    } label: {
                        SettingsRow(icon: "questionmark.circle.fill", title: "帮助与反馈", color: .pinPrimary)
                    }
                    
                    HStack {
                        SettingsRow(icon: "info.circle.fill", title: "版本", color: .pinTextSecondary)
                        Spacer()
                        Text(AppConstants.appVersion)
                            .font(.pinBody)
                            .foregroundColor(.pinTextSecondary)
                    }
                }
                
                // 退出登录
                Section {
                    Button(role: .destructive) {
                        // TODO: 退出登录
                    } label: {
                        HStack {
                            Spacer()
                            Text("退出登录")
                                .font(.pinBodyBold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: PinSpacing.md) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(color)
                .cornerRadius(6)
            
            Text(title)
                .font(.pinBody)
                .foregroundColor(.pinTextPrimary)
        }
    }
}

#Preview {
    SettingsView()
}
