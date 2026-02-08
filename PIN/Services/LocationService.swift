//
//  LocationService.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
import CoreLocation
import Combine

/// 定位服务
class LocationService: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLocationEnabled: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let locationManager = CLLocationManager()
    
    // MARK: - Initialization
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // 10米更新一次
    }
    
    // MARK: - Public Methods
    /// 请求定位权限
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    /// 开始定位
    func startUpdating() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            requestPermission()
            return
        }
        locationManager.startUpdatingLocation()
    }
    
    /// 停止定位
    func stopUpdating() {
        locationManager.stopUpdatingLocation()
    }
    
    /// 获取当前坐标
    var currentCoordinate: CLLocationCoordinate2D? {
        currentLocation?.coordinate
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            isLocationEnabled = true
            startUpdating()
        case .denied, .restricted:
            isLocationEnabled = false
            errorMessage = "定位权限被拒绝，请在设置中开启"
        case .notDetermined:
            isLocationEnabled = false
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                errorMessage = "定位权限被拒绝"
            case .locationUnknown:
                errorMessage = "无法获取位置信息"
            default:
                errorMessage = "定位失败: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - Geocoding
extension LocationService {
    /// 反向地理编码获取地址
    func reverseGeocode(_ coordinate: CLLocationCoordinate2D) async -> String? {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let placemark = placemarks.first {
                // 构建地址字符串
                var components: [String] = []
                if let name = placemark.name {
                    components.append(name)
                }
                if let locality = placemark.locality {
                    components.append(locality)
                }
                if let country = placemark.country {
                    components.append(country)
                }
                return components.joined(separator: ", ")
            }
        } catch {
            print("Geocoding error: \(error)")
        }
        return nil
    }
}
