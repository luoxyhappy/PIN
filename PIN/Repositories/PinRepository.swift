//
//  PinRepository.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
import Combine

/// 钉子数据仓库协议
protocol PinRepositoryProtocol {
    func fetchPins(for userId: UUID) async throws -> [Pin]
    func savePin(_ pin: Pin) async throws
    func deletePin(_ pin: Pin) async throws
    func addRecord(to pin: Pin, record: PinRecord) async throws -> Pin
    func deleteRecord(_ record: PinRecord, from pin: Pin) async throws -> Pin
}

/// 钉子数据仓库实现
class PinRepository: PinRepositoryProtocol {
    static let shared = PinRepository()
    
    private let dataManager = DataManager.shared
    private var cachedPins: [Pin] = []
    
    private init() {
        loadFromDisk()
    }
    
    // MARK: - Private Methods
    private func loadFromDisk() {
        cachedPins = dataManager.loadPins()
        // 如果本地没有数据，加载模拟数据
        if cachedPins.isEmpty {
            cachedPins = Pin.mockPins
            saveToDisk()
        }
    }
    
    private func saveToDisk() {
        dataManager.savePins(cachedPins)
    }
    
    // MARK: - PinRepositoryProtocol
    func fetchPins(for userId: UUID) async throws -> [Pin] {
        // 模拟网络延迟
        try await Task.sleep(nanoseconds: 200_000_000)
        return cachedPins.filter { $0.userId == userId }
    }
    
    func fetchAllPins() async throws -> [Pin] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return cachedPins
    }
    
    func savePin(_ pin: Pin) async throws {
        try await Task.sleep(nanoseconds: 100_000_000)
        
        if let index = cachedPins.firstIndex(where: { $0.id == pin.id }) {
            cachedPins[index] = pin
        } else {
            cachedPins.append(pin)
        }
        saveToDisk()
    }
    
    func deletePin(_ pin: Pin) async throws {
        try await Task.sleep(nanoseconds: 100_000_000)
        
        cachedPins.removeAll { $0.id == pin.id }
        saveToDisk()
    }
    
    func addRecord(to pin: Pin, record: PinRecord) async throws -> Pin {
        try await Task.sleep(nanoseconds: 100_000_000)
        
        guard let index = cachedPins.firstIndex(where: { $0.id == pin.id }) else {
            throw RepositoryError.pinNotFound
        }
        
        var updatedPin = cachedPins[index]
        updatedPin.records.append(record)
        updatedPin.updatedAt = Date()
        cachedPins[index] = updatedPin
        saveToDisk()
        
        return updatedPin
    }
    
    func deleteRecord(_ record: PinRecord, from pin: Pin) async throws -> Pin {
        try await Task.sleep(nanoseconds: 100_000_000)
        
        guard let index = cachedPins.firstIndex(where: { $0.id == pin.id }) else {
            throw RepositoryError.pinNotFound
        }
        
        var updatedPin = cachedPins[index]
        updatedPin.records.removeAll { $0.id == record.id }
        updatedPin.updatedAt = Date()
        cachedPins[index] = updatedPin
        saveToDisk()
        
        return updatedPin
    }
    
    // MARK: - Sync (占位实现)
    func syncWithCloud() async throws {
        // TODO: 实现CloudKit同步
        print("Syncing with cloud...")
        try await Task.sleep(nanoseconds: 500_000_000)
        print("Sync completed")
    }
    
    func getUnsyncedPins() -> [Pin] {
        cachedPins.filter { !$0.isSynced }
    }
}

// MARK: - Repository Errors
enum RepositoryError: LocalizedError {
    case pinNotFound
    case saveFailed
    case networkError
    case syncFailed
    
    var errorDescription: String? {
        switch self {
        case .pinNotFound:
            return "找不到指定的钉子"
        case .saveFailed:
            return "保存失败，请重试"
        case .networkError:
            return "网络连接失败"
        case .syncFailed:
            return "同步失败，请检查网络"
        }
    }
}
