//
//  PinViewModel.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
import CoreLocation
import Combine

/// 钉子视图模型
@MainActor
class PinViewModel: ObservableObject {
    // MARK: - Published Properties
    /// 当前钉子
    @Published var pin: Pin
    /// 是否正在加载
    @Published var isLoading: Bool = false
    /// 是否正在保存
    @Published var isSaving: Bool = false
    /// 错误信息
    @Published var errorMessage: String?
    /// 成功信息
    @Published var successMessage: String?
    
    // MARK: - Computed Properties
    /// 记录列表（按时间倒序）
    var sortedRecords: [PinRecord] {
        pin.records.sorted { $0.createdAt > $1.createdAt }
    }
    
    // MARK: - Initialization
    init(pin: Pin) {
        self.pin = pin
    }
    
    // MARK: - Public Methods
    /// 添加新记录
    func addRecord(content: String?, imageURLs: [String] = [], localImagePaths: [String] = []) async -> Bool {
        isSaving = true
        errorMessage = nil
        
        let record = PinRecord(
            pinId: pin.id,
            content: content,
            imageURLs: imageURLs,
            localImagePaths: localImagePaths
        )
        
        // TODO: 保存到Repository
        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        pin.records.append(record)
        pin.updatedAt = Date()
        
        isSaving = false
        successMessage = "记录添加成功"
        return true
    }
    
    /// 更新记录
    func updateRecord(_ record: PinRecord, content: String?, imageURLs: [String]) async -> Bool {
        isSaving = true
        errorMessage = nil
        
        guard let index = pin.records.firstIndex(where: { $0.id == record.id }) else {
            errorMessage = "记录不存在"
            isSaving = false
            return false
        }
        
        // TODO: 保存到Repository
        try? await Task.sleep(nanoseconds: 300_000_000)
        
        pin.records[index].content = content
        pin.records[index].imageURLs = imageURLs
        pin.records[index].updatedAt = Date()
        pin.updatedAt = Date()
        
        isSaving = false
        successMessage = "记录更新成功"
        return true
    }
    
    /// 删除记录
    func deleteRecord(_ record: PinRecord) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // TODO: 从Repository删除
        try? await Task.sleep(nanoseconds: 300_000_000)
        
        pin.records.removeAll { $0.id == record.id }
        pin.updatedAt = Date()
        
        isLoading = false
        successMessage = "记录删除成功"
        return true
    }
    
    /// 更新钉子信息
    func updatePin(placeName: String? = nil, privacy: PinPrivacy? = nil) async -> Bool {
        isSaving = true
        errorMessage = nil
        
        // TODO: 保存到Repository
        try? await Task.sleep(nanoseconds: 300_000_000)
        
        if let placeName = placeName {
            pin.placeName = placeName
        }
        if let privacy = privacy {
            pin.privacy = privacy
        }
        pin.updatedAt = Date()
        
        isSaving = false
        successMessage = "钉子更新成功"
        return true
    }
    
    /// 清除消息
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}
