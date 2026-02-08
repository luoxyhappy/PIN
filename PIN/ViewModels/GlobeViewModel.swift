//
//  GlobeViewModel.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
import CoreLocation
import Combine

/// 共享的钉子数据仓库 - 用于跨视图共享钉子数据
@MainActor
class SharedPinRepository: ObservableObject {
    @Published var pins: [Pin] = []
    @Published var isLoading: Bool = false
    
    init() {
        loadPins()
    }
    
    func loadPins() {
        // 从本地加载或使用模拟数据
        let savedPins = DataManager.shared.loadPins()
        pins = savedPins.isEmpty ? Pin.mockPins : savedPins
    }
    
    func addPin(_ pin: Pin) {
        pins.append(pin)
        savePins()
    }
    
    func deletePin(_ pin: Pin) {
        pins.removeAll { $0.id == pin.id }
        savePins()
    }
    
    func updatePin(_ pin: Pin) {
        if let index = pins.firstIndex(where: { $0.id == pin.id }) {
            pins[index] = pin
            savePins()
        }
    }
    
    private func savePins() {
        DataManager.shared.savePins(pins)
    }
}

/// 地球仪视图模型
@MainActor
class GlobeViewModel: ObservableObject {
    // MARK: - Published Properties
    /// 所有钉子
    @Published var pins: [Pin] = []
    /// 选中的钉子
    @Published var selectedPin: Pin?
    /// 当前用户位置
    @Published var userLocation: CLLocationCoordinate2D?
    /// 是否正在加载
    @Published var isLoading: Bool = false
    /// 错误信息
    @Published var errorMessage: String?
    
    /// 共享数据仓库引用
    weak var sharedRepository: SharedPinRepository?
    
    // MARK: - Statistics
    /// 钉子总数
    var totalPinCount: Int {
        pins.count
    }
    
    /// 访问过的国家/地区数量（简化版，实际需要反向地理编码）
    var countryCount: Int {
        // 简化实现：根据经度大致分区
        Set(pins.map { regionForCoordinate($0.coordinate) }).count
    }
    
    // MARK: - Initialization
    init() {}
    
    // MARK: - Public Methods
    /// 从共享仓库同步数据
    func syncWithRepository(_ repository: SharedPinRepository) {
        sharedRepository = repository
        pins = repository.pins
    }
    
    /// 加载钉子数据
    func loadPins() async {
        isLoading = true
        errorMessage = nil
        
        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        if let repo = sharedRepository {
            pins = repo.pins
        } else {
            pins = Pin.mockPins
        }
        isLoading = false
    }
    
    /// 选择钉子
    func selectPin(_ pin: Pin?) {
        selectedPin = pin
    }
    
    /// 添加新钉子
    func addPin(at coordinate: CLLocationCoordinate2D, placeName: String) {
        let newPin = Pin(
            userId: User.mock.id,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            placeName: placeName
        )
        pins.append(newPin)
        sharedRepository?.addPin(newPin)
    }
    
    /// 删除钉子
    func deletePin(_ pin: Pin) {
        pins.removeAll { $0.id == pin.id }
        if selectedPin?.id == pin.id {
            selectedPin = nil
        }
        sharedRepository?.deletePin(pin)
    }
    
    /// 更新用户位置
    func updateUserLocation(_ location: CLLocationCoordinate2D) {
        userLocation = location
    }
    
    /// 根据坐标获取区域（简化版）
    private func regionForCoordinate(_ coordinate: CLLocationCoordinate2D) -> String {
        let lon = coordinate.longitude
        if lon < -30 {
            return "Americas"
        } else if lon < 60 {
            return "Europe/Africa"
        } else {
            return "Asia/Pacific"
        }
    }
}
