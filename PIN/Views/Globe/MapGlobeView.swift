//
//  MapGlobeView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI
import MapKit

/// 使用Apple Maps的3D地球视图
struct MapGlobeView: UIViewRepresentable {
    let pins: [Pin]
    var mapStyle: MapStyleType = .satellite
    var onPinTapped: ((Pin) -> Void)?
    var onLocationTapped: ((Double, Double) -> Void)?
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        
        // 设置地图样式
        configureMapStyle(mapView)
        
        // 设置为3D globe模式 (iOS 17+)
        if #available(iOS 17.0, *) {
            mapView.camera = MKMapCamera(lookingAtCenter: CLLocationCoordinate2D(latitude: 30, longitude: 120), fromDistance: 30000000, pitch: 0, heading: 0)
        } else {
            let camera = MKMapCamera(lookingAtCenter: CLLocationCoordinate2D(latitude: 30, longitude: 120), fromDistance: 30000000, pitch: 0, heading: 0)
            mapView.setCamera(camera, animated: false)
        }
        
        mapView.delegate = context.coordinator
        mapView.showsCompass = false
        mapView.showsScale = false
        mapView.isRotateEnabled = true
        mapView.isPitchEnabled = true
        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        
        // 添加长按手势来打钉子
        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.5
        mapView.addGestureRecognizer(longPress)
        
        // 添加点击手势来选择钉子
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        mapView.addGestureRecognizer(tap)
        
        // 添加初始钉子
        addPinAnnotations(to: mapView)
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // 更新地图样式
        configureMapStyle(mapView)
        
        // 更新钉子标注
        let existingAnnotations = mapView.annotations.compactMap { $0 as? PinAnnotation }
        let existingIds = Set(existingAnnotations.map { $0.pin.id })
        let newIds = Set(pins.map { $0.id })
        
        // 移除不存在的
        let toRemove = existingAnnotations.filter { !newIds.contains($0.pin.id) }
        mapView.removeAnnotations(toRemove)
        
        // 添加新的
        let toAdd = pins.filter { !existingIds.contains($0.id) }
        for pin in toAdd {
            let annotation = PinAnnotation(pin: pin)
            mapView.addAnnotation(annotation)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    /// 配置地图样式
    private func configureMapStyle(_ mapView: MKMapView) {
        if #available(iOS 16.0, *) {
            switch mapStyle {
            case .satellite:
                // 卫星图 - 真实地球
                let config = MKImageryMapConfiguration(elevationStyle: .realistic)
                mapView.preferredConfiguration = config
            case .standard:
                // 标准地图 - 简约2D风格
                let config = MKStandardMapConfiguration(elevationStyle: .flat, emphasisStyle: .default)
                config.showsTraffic = false
                mapView.preferredConfiguration = config
            case .hybrid:
                // 混合模式 - 卫星+标注
                let config = MKHybridMapConfiguration(elevationStyle: .realistic)
                mapView.preferredConfiguration = config
            }
        } else {
            // iOS 16以下使用旧API
            switch mapStyle {
            case .satellite:
                mapView.mapType = .satelliteFlyover
            case .standard:
                mapView.mapType = .standard
            case .hybrid:
                mapView.mapType = .hybridFlyover
            }
        }
    }
    
    private func addPinAnnotations(to mapView: MKMapView) {
        for pin in pins {
            let annotation = PinAnnotation(pin: pin)
            mapView.addAnnotation(annotation)
        }
    }
    
    // MARK: - Coordinator
    class Coordinator: NSObject, MKMapViewDelegate {
        let parent: MapGlobeView
        
        init(_ parent: MapGlobeView) {
            self.parent = parent
        }
        
        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began,
                  let mapView = gesture.view as? MKMapView else { return }
            
            let point = gesture.location(in: mapView)
            let coordinate = mapView.convert(point, toCoordinateFrom: mapView)
            parent.onLocationTapped?(coordinate.latitude, coordinate.longitude)
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let mapView = gesture.view as? MKMapView else { return }
            let point = gesture.location(in: mapView)
            
            // 检查是否点击了annotation
            for annotation in mapView.annotations {
                if let pinAnnotation = annotation as? PinAnnotation {
                    if let view = mapView.view(for: annotation) {
                        let annotationPoint = mapView.convert(annotation.coordinate, toPointTo: mapView)
                        let distance = sqrt(pow(point.x - annotationPoint.x, 2) + pow(point.y - annotationPoint.y, 2))
                        if distance < 44 {
                            parent.onPinTapped?(pinAnnotation.pin)
                            return
                        }
                    }
                }
            }
        }
        
        // MARK: - MKMapViewDelegate
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let pinAnnotation = annotation as? PinAnnotation else { return nil }
            
            let identifier = "PinMarker"
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
            
            if annotationView == nil {
                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
                
                // 添加详情按钮
                annotationView?.rightCalloutAccessoryView = UIButton(type: .detailDisclosure)
            } else {
                annotationView?.annotation = annotation
            }
            
            // 使用系统图钉样式 - 自动处理3D方向和插入效果
            annotationView?.markerTintColor = UIColor(red: 0.9, green: 0.25, blue: 0.2, alpha: 1.0) // 红色图钉
            annotationView?.glyphImage = UIImage(systemName: "mappin")
            annotationView?.titleVisibility = .adaptive
            annotationView?.subtitleVisibility = .adaptive
            
            // 开启3D效果 - 图钉会自动垂直于地球表面
            annotationView?.displayPriority = .required
            
            return annotationView
        }
        
        func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
            guard let pinAnnotation = annotation as? PinAnnotation else { return }
            parent.onPinTapped?(pinAnnotation.pin)
        }
        
        func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
            guard let pinAnnotation = view.annotation as? PinAnnotation else { return }
            parent.onPinTapped?(pinAnnotation.pin)
        }
    }
}

// MARK: - Pin Annotation
class PinAnnotation: NSObject, MKAnnotation {
    let pin: Pin
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude)
    }
    
    var title: String? {
        pin.placeName
    }
    
    var subtitle: String? {
        "\(pin.recordCount)条记录"
    }
    
    init(pin: Pin) {
        self.pin = pin
        super.init()
    }
}

#Preview {
    MapGlobeView(pins: Pin.mockPins)
        .ignoresSafeArea()
}
