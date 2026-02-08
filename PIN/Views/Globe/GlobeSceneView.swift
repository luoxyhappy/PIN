//
//  GlobeSceneView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI
import SceneKit

/// 3D地球仪SceneKit封装
struct GlobeSceneView: UIViewRepresentable {
    let pins: [Pin]
    var onPinTapped: ((Pin) -> Void)?
    var onLocationTapped: ((Double, Double) -> Void)?
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = createScene()
        scnView.backgroundColor = UIColor(Color.pinDarkBg)
        scnView.allowsCameraControl = true
        scnView.autoenablesDefaultLighting = false
        scnView.antialiasingMode = .multisampling4X
        
        // 添加点击手势
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tapGesture)
        
        context.coordinator.scnView = scnView
        
        return scnView
    }
    
    func updateUIView(_ scnView: SCNView, context: Context) {
        // 更新钉子
        context.coordinator.updatePins(pins, in: scnView.scene)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Scene Creation
    private func createScene() -> SCNScene {
        let scene = SCNScene()
        
        // 添加地球
        let earthNode = createEarthNode()
        scene.rootNode.addChildNode(earthNode)
        
        // 添加环境光
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = UIColor(white: 0.4, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLight)
        
        // 添加定向光（模拟太阳）
        let sunLight = SCNNode()
        sunLight.light = SCNLight()
        sunLight.light?.type = .directional
        sunLight.light?.color = UIColor(white: 0.8, alpha: 1.0)
        sunLight.position = SCNVector3(5, 5, 5)
        sunLight.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(sunLight)
        
        // 添加星空背景
        scene.background.contents = createStarfieldImage()
        
        // 添加初始钉子
        for pin in pins {
            let pinNode = createPinNode(for: pin)
            earthNode.addChildNode(pinNode)
        }
        
        return scene
    }
    
    private func createEarthNode() -> SCNNode {
        let sphere = SCNSphere(radius: CGFloat(AppConstants.Globe.earthRadius))
        sphere.segmentCount = 96
        
        // 地球材质
        let material = SCNMaterial()
        
        // 使用程序生成的地球纹理
        material.diffuse.contents = createEarthTexture()
        material.specular.contents = UIColor(white: 0.3, alpha: 1.0)
        material.shininess = 0.1
        
        sphere.materials = [material]
        
        let earthNode = SCNNode(geometry: sphere)
        earthNode.name = "earth"
        
        // 地球自转动画
        let rotation = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 60)
        earthNode.runAction(SCNAction.repeatForever(rotation))
        
        return earthNode
    }
    
    private func createPinNode(for pin: Pin) -> SCNNode {
        // 钉子组合节点
        let pinNode = SCNNode()
        pinNode.name = "pin_\(pin.id.uuidString)"
        
        // 钉子头（球形）
        let headGeometry = SCNSphere(radius: CGFloat(AppConstants.Pin.markerSize))
        let headMaterial = SCNMaterial()
        headMaterial.diffuse.contents = UIColor(Color.pinMarkerDefault)
        headMaterial.emission.contents = UIColor(Color.pinMarkerDefault.opacity(0.3))
        headGeometry.materials = [headMaterial]
        let headNode = SCNNode(geometry: headGeometry)
        
        // 钉子针（圆锥）
        let needleGeometry = SCNCone(topRadius: 0, bottomRadius: CGFloat(AppConstants.Pin.markerSize * 0.3), height: CGFloat(AppConstants.Pin.markerHeight))
        let needleMaterial = SCNMaterial()
        needleMaterial.diffuse.contents = UIColor(Color.pinMarkerDefault)
        needleGeometry.materials = [needleMaterial]
        let needleNode = SCNNode(geometry: needleGeometry)
        needleNode.position = SCNVector3(0, -Float(AppConstants.Pin.markerHeight) / 2, 0)
        
        pinNode.addChildNode(headNode)
        pinNode.addChildNode(needleNode)
        
        // 计算位置
        let position = coordinateToPosition(latitude: pin.latitude, longitude: pin.longitude, radius: AppConstants.Globe.earthRadius)
        pinNode.position = position
        
        // 使钉子指向地球表面外侧
        let up = SCNVector3(0, 1, 0)
        pinNode.look(at: SCNVector3(position.x * 2, position.y * 2, position.z * 2), up: up, localFront: SCNVector3(0, -1, 0))
        
        return pinNode
    }
    
    /// 经纬度转3D坐标
    private func coordinateToPosition(latitude: Double, longitude: Double, radius: Float) -> SCNVector3 {
        let latRad = latitude * .pi / 180
        let lonRad = longitude * .pi / 180
        
        let x = radius * Float(cos(latRad) * cos(lonRad))
        let y = radius * Float(sin(latRad))
        let z = radius * Float(cos(latRad) * sin(lonRad))
        
        // 提升到地球表面之上
        let elevatedRadius = radius + AppConstants.Pin.markerHeight
        let scale = elevatedRadius / radius
        
        return SCNVector3(x * scale, y * scale, z * scale)
    }
    
    /// 创建简单的地球纹理
    private func createEarthTexture() -> UIImage {
        let size = CGSize(width: 1024, height: 512)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // 海洋颜色
            UIColor(red: 0.1, green: 0.3, blue: 0.5, alpha: 1.0).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // 简单的大陆块（简化版）
            UIColor(red: 0.3, green: 0.5, blue: 0.3, alpha: 1.0).setFill()
            
            // 亚洲
            let asia = UIBezierPath(ovalIn: CGRect(x: 600, y: 100, width: 300, height: 200))
            asia.fill()
            
            // 欧洲
            let europe = UIBezierPath(ovalIn: CGRect(x: 480, y: 80, width: 150, height: 100))
            europe.fill()
            
            // 非洲
            let africa = UIBezierPath(ovalIn: CGRect(x: 480, y: 200, width: 120, height: 180))
            africa.fill()
            
            // 北美
            let northAmerica = UIBezierPath(ovalIn: CGRect(x: 100, y: 80, width: 200, height: 150))
            northAmerica.fill()
            
            // 南美
            let southAmerica = UIBezierPath(ovalIn: CGRect(x: 200, y: 280, width: 100, height: 180))
            southAmerica.fill()
            
            // 澳大利亚
            let australia = UIBezierPath(ovalIn: CGRect(x: 800, y: 320, width: 100, height: 80))
            australia.fill()
        }
    }
    
    /// 创建星空背景
    private func createStarfieldImage() -> UIImage {
        let size = CGSize(width: 2048, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // 深空背景
            UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1.0).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // 绘制星星
            UIColor.white.setFill()
            for _ in 0..<500 {
                let x = CGFloat.random(in: 0..<size.width)
                let y = CGFloat.random(in: 0..<size.height)
                let starSize = CGFloat.random(in: 1...3)
                let starPath = UIBezierPath(ovalIn: CGRect(x: x, y: y, width: starSize, height: starSize))
                starPath.fill()
            }
        }
    }
    
    // MARK: - Coordinator
    class Coordinator: NSObject {
        let parent: GlobeSceneView
        weak var scnView: SCNView?
        
        init(_ parent: GlobeSceneView) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let scnView = scnView else { return }
            let location = gesture.location(in: scnView)
            
            let hitResults = scnView.hitTest(location, options: [
                .searchMode: SCNHitTestSearchMode.closest.rawValue
            ])
            
            for result in hitResults {
                // 检查是否点击了钉子
                if let nodeName = result.node.name, nodeName.hasPrefix("pin_") {
                    let pinId = String(nodeName.dropFirst(4))
                    if let pin = parent.pins.first(where: { $0.id.uuidString == pinId }) {
                        parent.onPinTapped?(pin)
                        return
                    }
                }
                
                // 检查父节点是否是钉子
                if let parentName = result.node.parent?.name, parentName.hasPrefix("pin_") {
                    let pinId = String(parentName.dropFirst(4))
                    if let pin = parent.pins.first(where: { $0.id.uuidString == pinId }) {
                        parent.onPinTapped?(pin)
                        return
                    }
                }
                
                // 点击地球表面
                if result.node.name == "earth" {
                    let (lat, lon) = positionToCoordinate(result.localCoordinates)
                    parent.onLocationTapped?(lat, lon)
                    return
                }
            }
        }
        
        /// 3D坐标转经纬度
        private func positionToCoordinate(_ position: SCNVector3) -> (latitude: Double, longitude: Double) {
            let radius = sqrt(position.x * position.x + position.y * position.y + position.z * position.z)
            let lat = asin(position.y / radius) * 180 / .pi
            let lon = atan2(position.z, position.x) * 180 / .pi
            return (Double(lat), Double(lon))
        }
        
        func updatePins(_ pins: [Pin], in scene: SCNScene?) {
            guard let scene = scene,
                  let earthNode = scene.rootNode.childNode(withName: "earth", recursively: false) else { return }
            
            // 移除旧的钉子
            let oldPins = earthNode.childNodes.filter { $0.name?.hasPrefix("pin_") ?? false }
            oldPins.forEach { $0.removeFromParentNode() }
            
            // 添加新的钉子
            for pin in pins {
                let pinNode = parent.createPinNode(for: pin)
                earthNode.addChildNode(pinNode)
            }
        }
    }
}

// MARK: - SCNVector3 Extension
extension SCNVector3 {
    func normalized() -> SCNVector3 {
        let length = sqrt(x * x + y * y + z * z)
        return SCNVector3(x / length, y / length, z / length)
    }
}

#Preview {
    GlobeSceneView(pins: Pin.mockPins)
        .ignoresSafeArea()
}
