//
//  PinDetailView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 钉子详情视图
struct PinDetailView: View {
    let pin: Pin
    
    @StateObject private var viewModel: PinViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showAddRecord = false
    @State private var showDeleteAlert = false
    
    init(pin: Pin) {
        self.pin = pin
        self._viewModel = StateObject(wrappedValue: PinViewModel(pin: pin))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 头部图片区域
                    headerSection
                    
                    // 地点信息
                    locationInfoSection
                        .padding(.horizontal, PinSpacing.md)
                        .padding(.top, PinSpacing.md)
                    
                    // 记录列表
                    recordsSection
                        .padding(.horizontal, PinSpacing.md)
                        .padding(.top, PinSpacing.lg)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.pinTextSecondary)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text(viewModel.pin.placeName)
                        .font(.pinHeadline)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            // TODO: 编辑钉子
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        
                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.pinTextSecondary)
                    }
                }
            }
            .sheet(isPresented: $showAddRecord) {
                AddRecordSheet(viewModel: viewModel)
                    .presentationDetents([.medium, .large])
            }
            .alert("删除钉子", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    // TODO: 删除钉子
                    dismiss()
                }
            } message: {
                Text("确定要删除这个钉子吗？所有记录都将被删除。")
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
            // 背景图片或渐变
            if let firstImage = viewModel.pin.latestRecord?.allImages.first {
                AsyncImage(url: URL(string: firstImage)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    gradientBackground
                }
                .frame(height: 200)
                .clipped()
            } else {
                gradientBackground
                    .frame(height: 200)
            }
            
            // 渐变遮罩
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // 钉子图标
            VStack(alignment: .leading, spacing: PinSpacing.xs) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.pinMarkerDefault)
                    .shadow(radius: 3)
            }
            .padding(PinSpacing.md)
        }
    }
    
    private var gradientBackground: some View {
        LinearGradient(
            colors: [.pinPrimary, .pinSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // MARK: - Location Info Section
    private var locationInfoSection: some View {
        VStack(alignment: .leading, spacing: PinSpacing.sm) {
            // 地点名称
            HStack {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.pinPrimary)
                Text(viewModel.pin.placeName)
                    .font(.pinHeadline)
                    .foregroundColor(.pinTextPrimary)
                
                Spacer()
                
                // 隐私标签
                Label(viewModel.pin.privacy.title, systemImage: viewModel.pin.privacy.icon)
                    .font(.pinSmall)
                    .foregroundColor(.pinTextSecondary)
                    .padding(.horizontal, PinSpacing.sm)
                    .padding(.vertical, PinSpacing.xs)
                    .background(Color.pinBackground)
                    .cornerRadius(PinCornerRadius.sm)
            }
            
            // 首次打卡时间
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.pinTextSecondary)
                Text("首次打卡: \(viewModel.pin.firstVisitDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.pinCaption)
                    .foregroundColor(.pinTextSecondary)
            }
            
            // 坐标
            HStack {
                Image(systemName: "location")
                    .foregroundColor(.pinTextSecondary)
                Text("经度 \(viewModel.pin.longitude, specifier: "%.4f"), 纬度 \(viewModel.pin.latitude, specifier: "%.4f")")
                    .font(.pinSmall)
                    .foregroundColor(.pinTextSecondary)
            }
        }
        .padding(PinSpacing.md)
        .background(Color.pinSurface)
        .cornerRadius(PinCornerRadius.lg)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    // MARK: - Records Section
    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: PinSpacing.md) {
            // 标题和添加按钮
            HStack {
                Text("记录 (\(viewModel.pin.recordCount))")
                    .font(.pinSubheadline)
                    .foregroundColor(.pinTextPrimary)
                
                Spacer()
                
                Button {
                    showAddRecord = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.pinPrimary)
                        .font(.title2)
                }
            }
            
            // 记录列表
            if viewModel.sortedRecords.isEmpty {
                emptyRecordsView
            } else {
                ForEach(viewModel.sortedRecords) { record in
                    PinRecordCard(record: record)
                }
            }
        }
    }
    
    private var emptyRecordsView: some View {
        VStack(spacing: PinSpacing.md) {
            Image(systemName: "doc.text")
                .font(.system(size: 40))
                .foregroundColor(.pinTextPlaceholder)
            
            Text("还没有记录")
                .font(.pinBody)
                .foregroundColor(.pinTextSecondary)
            
            Text("点击右上角的 + 添加第一条记录")
                .font(.pinCaption)
                .foregroundColor(.pinTextPlaceholder)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PinSpacing.xxl)
    }
}

// MARK: - Pin Record Card
struct PinRecordCard: View {
    let record: PinRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: PinSpacing.sm) {
            // 日期
            Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.pinSmall)
                .foregroundColor(.pinTextSecondary)
            
            // 内容
            if let content = record.content, !content.isEmpty {
                Text(content)
                    .font(.pinBody)
                    .foregroundColor(.pinTextPrimary)
                    .lineLimit(5)
            }
            
            // 图片预览
            if !record.allImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: PinSpacing.sm) {
                        ForEach(record.allImages.prefix(5), id: \.self) { imageUrl in
                            AsyncImage(url: URL(string: imageUrl)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle()
                                    .fill(Color.pinBackground)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .foregroundColor(.pinTextPlaceholder)
                                    }
                            }
                            .frame(width: 80, height: 80)
                            .cornerRadius(PinCornerRadius.sm)
                        }
                    }
                }
            }
        }
        .padding(PinSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.pinSurface)
        .cornerRadius(PinCornerRadius.lg)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
    }
}

// MARK: - Add Record Sheet
struct AddRecordSheet: View {
    @ObservedObject var viewModel: PinViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var content: String = ""
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: PinSpacing.md) {
                Text("添加新记录")
                    .font(.pinHeadline)
                    .foregroundColor(.pinTextPrimary)
                
                TextEditor(text: $content)
                    .frame(minHeight: 150)
                    .padding(PinSpacing.sm)
                    .background(Color.pinBackground)
                    .cornerRadius(PinCornerRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: PinCornerRadius.md)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                
                // 照片按钮
                Button {
                    // TODO: 选择照片
                } label: {
                    HStack {
                        Image(systemName: "photo.badge.plus")
                        Text("添加照片")
                    }
                    .foregroundColor(.pinPrimary)
                    .padding(PinSpacing.md)
                    .frame(maxWidth: .infinity)
                    .background(Color.pinPrimary.opacity(0.1))
                    .cornerRadius(PinCornerRadius.md)
                }
                
                Spacer()
            }
            .padding(PinSpacing.md)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            await viewModel.addRecord(content: content)
                            dismiss()
                        }
                    }
                    .disabled(content.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    PinDetailView(pin: Pin.mockTokyo)
}
