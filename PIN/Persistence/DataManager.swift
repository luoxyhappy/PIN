//
//  DataManager.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// 本地数据管理器
class DataManager {
    static let shared = DataManager()
    
    private let userDefaults = UserDefaults.standard
    private let fileManager = FileManager.default
    
    private init() {}
    
    // MARK: - User Defaults Keys
    private enum Keys {
        static let currentUser = "currentUser"
        static let pins = "pins"
        static let isFirstLaunch = "isFirstLaunch"
        static let lastSyncDate = "lastSyncDate"
    }
    
    // MARK: - Documents Directory
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var pinsDirectory: URL {
        let url = documentsDirectory.appendingPathComponent("Pins", isDirectory: true)
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    private var imagesDirectory: URL {
        let url = documentsDirectory.appendingPathComponent("Images", isDirectory: true)
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    // MARK: - User Management
    var currentUser: User? {
        get {
            guard let data = userDefaults.data(forKey: Keys.currentUser) else { return nil }
            return try? JSONDecoder().decode(User.self, from: data)
        }
        set {
            if let newValue = newValue {
                let data = try? JSONEncoder().encode(newValue)
                userDefaults.set(data, forKey: Keys.currentUser)
            } else {
                userDefaults.removeObject(forKey: Keys.currentUser)
            }
        }
    }
    
    // MARK: - Pins Management
    func savePins(_ pins: [Pin]) {
        do {
            let data = try JSONEncoder().encode(pins)
            let url = pinsDirectory.appendingPathComponent("pins.json")
            try data.write(to: url)
        } catch {
            print("Error saving pins: \(error)")
        }
    }
    
    func loadPins() -> [Pin] {
        let url = pinsDirectory.appendingPathComponent("pins.json")
        guard fileManager.fileExists(atPath: url.path) else { return [] }
        
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([Pin].self, from: data)
        } catch {
            print("Error loading pins: \(error)")
            return []
        }
    }
    
    func savePin(_ pin: Pin) {
        var pins = loadPins()
        if let index = pins.firstIndex(where: { $0.id == pin.id }) {
            pins[index] = pin
        } else {
            pins.append(pin)
        }
        savePins(pins)
    }
    
    func deletePin(_ pin: Pin) {
        var pins = loadPins()
        pins.removeAll { $0.id == pin.id }
        savePins(pins)
    }
    
    // MARK: - Image Management
    func saveImage(_ image: UIImage, for recordId: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        let fileName = "\(recordId.uuidString)_\(UUID().uuidString).jpg"
        let url = imagesDirectory.appendingPathComponent(fileName)
        
        do {
            try data.write(to: url)
            return url.path
        } catch {
            print("Error saving image: \(error)")
            return nil
        }
    }
    
    func loadImage(from path: String) -> UIImage? {
        guard fileManager.fileExists(atPath: path) else { return nil }
        return UIImage(contentsOfFile: path)
    }
    
    func deleteImage(at path: String) {
        try? fileManager.removeItem(atPath: path)
    }
    
    // MARK: - First Launch
    var isFirstLaunch: Bool {
        get { !userDefaults.bool(forKey: Keys.isFirstLaunch) }
        set { userDefaults.set(!newValue, forKey: Keys.isFirstLaunch) }
    }
    
    // MARK: - Sync
    var lastSyncDate: Date? {
        get { userDefaults.object(forKey: Keys.lastSyncDate) as? Date }
        set { userDefaults.set(newValue, forKey: Keys.lastSyncDate) }
    }
    
    // MARK: - Clear All Data
    func clearAllData() {
        currentUser = nil
        try? fileManager.removeItem(at: pinsDirectory)
        try? fileManager.removeItem(at: imagesDirectory)
        userDefaults.removeObject(forKey: Keys.isFirstLaunch)
        userDefaults.removeObject(forKey: Keys.lastSyncDate)
    }
}

// MARK: - UIImage Extension
#if canImport(UIKit)
extension UIImage {
    func resized(to maxSize: CGFloat) -> UIImage {
        let ratio = min(maxSize / size.width, maxSize / size.height)
        if ratio >= 1 { return self }
        
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
#endif
