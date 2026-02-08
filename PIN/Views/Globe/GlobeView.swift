//
//  GlobeView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI
import CoreLocation

/// 地图样式
enum MapStyleType: String, CaseIterable {
    case satellite = "卫星"
    case standard = "标准"
    case hybrid = "混合"
    
    var icon: String {
        switch self {
        case .satellite: return "globe.americas.fill"
        case .standard: return "map"
        case .hybrid: return "map.fill"
        }
    }
}

/// 地球仪主视图
struct GlobeView: View {
    @EnvironmentObject var pinRepository: SharedPinRepository
    @StateObject private var viewModel = GlobeViewModel()
    @StateObject private var locationService = LocationService()
    
    @State private var showAddPinSheet = false
    @State private var showPinDetail = false
    @State private var tappedCoordinate: (lat: Double, lon: Double)?
    @State private var selectedMapStyle: MapStyleType = .satellite
    @State private var showMapStylePicker = false
    
    var body: some View {
        ZStack {
            // 地球仪地图
            MapGlobeView(
                pins: pinRepository.pins,
                mapStyle: selectedMapStyle,
                onPinTapped: { pin in
                    viewModel.selectPin(pin)
                    showPinDetail = true
                },
                onLocationTapped: { lat, lon in
                    tappedCoordinate = (lat, lon)
                    showAddPinSheet = true
                }
            )
            .ignoresSafeArea()
            
            // 顶部渐变遮罩
            VStack {
                LinearGradient(
                    colors: [Color.black.opacity(0.5), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 100)
                
                Spacer()
            }
            .ignoresSafeArea()
            
            // 内容层
            VStack {
                // 顶部工具栏
                topToolbar
                
                Spacer()
                
                // 统计栏
                statsBar
                
                // 打钉子按钮
                addPinButton
                    .padding(.bottom, PinSpacing.lg)
            }
            
            // 右侧图层选择器
            VStack {
                Spacer()
                mapStyleSelector
                    .padding(.bottom, 180)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.trailing, PinSpacing.md)
        }
        .sheet(isPresented: $showAddPinSheet) {
            AddPinSheet(
                coordinate: tappedCoordinate,
                locationService: locationService
            ) { placeName, coordinate in
                if let coord = coordinate {
                    let newPin = Pin(
                        userId: User.mock.id,
                        latitude: coord.latitude,
                        longitude: coord.longitude,
                        placeName: placeName
                    )
                    pinRepository.addPin(newPin)
                }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showPinDetail) {
            if let pin = viewModel.selectedPin {
                PinDetailView(pin: pin)
            }
        }
        .onAppear {
            locationService.requestPermission()
        }
    }
    
    // MARK: - Top Toolbar
    private var topToolbar: some View {
        HStack {
            // 定位按钮
            Button {
                locationService.startUpdating()
            } label: {
                Image(systemName: locationService.isLocationEnabled ? "location.fill" : "location")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(PinSpacing.sm)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            // 标题
            Text("我的地球")
                .font(.pinHeadline)
                .foregroundColor(.white)
            
            Spacer()
            
            // 设置按钮
            Button {
                // TODO: 打开设置
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(PinSpacing.sm)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, PinSpacing.md)
        .padding(.top, PinSpacing.md)
    }
    
    // MARK: - Stats Bar
    private var statsBar: some View {
        HStack(spacing: PinSpacing.xl) {
            StatItem(icon: "mappin.circle.fill", value: "\(pinRepository.pins.count)", label: "个钉子")
            
            Divider()
                .frame(height: 30)
                .background(Color.white.opacity(0.3))
            
            StatItem(icon: "globe.asia.australia.fill", value: "\(countryCount)", label: "个地区")
        }
        .padding(.vertical, PinSpacing.sm)
        .padding(.horizontal, PinSpacing.lg)
        .background(Color.white.opacity(0.15))
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .padding(.horizontal, PinSpacing.xl)
        .padding(.bottom, PinSpacing.md)
    }
    
    private var countryCount: Int {
        Set(pinRepository.pins.map { regionForCoordinate($0.coordinate) }).count
    }
    
    private func regionForCoordinate(_ coordinate: CLLocationCoordinate2D) -> String {
        let lon = coordinate.longitude
        if lon < -30 { return "Americas" }
        else if lon < 60 { return "Europe/Africa" }
        else { return "Asia/Pacific" }
    }
    
    // MARK: - Add Pin Button
    private var addPinButton: some View {
        Button {
            if let location = locationService.currentCoordinate {
                tappedCoordinate = (location.latitude, location.longitude)
            } else {
                tappedCoordinate = nil
            }
            showAddPinSheet = true
        } label: {
            HStack(spacing: PinSpacing.sm) {
                Image(systemName: "plus")
                    .font(.title2.bold())
                Text("打钉子")
                    .font(.pinButton)
            }
            .foregroundColor(.white)
            .padding(.horizontal, PinSpacing.xl)
            .padding(.vertical, PinSpacing.md)
            .background(Color.pinGradient)
            .clipShape(Capsule())
            .shadow(color: Color.pinPrimary.opacity(0.4), radius: 10, y: 5)
        }
    }
    
    // MARK: - Map Style Selector
    private var mapStyleSelector: some View {
        VStack(spacing: 0) {
            if showMapStylePicker {
                // 展开的选择器
                VStack(spacing: 0) {
                    ForEach(MapStyleType.allCases, id: \.self) { style in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedMapStyle = style
                                showMapStylePicker = false
                            }
                        } label: {
                            HStack(spacing: PinSpacing.sm) {
                                Image(systemName: style.icon)
                                    .font(.body)
                                Text(style.rawValue)
                                    .font(.pinCaption)
                            }
                            .foregroundColor(selectedMapStyle == style ? .pinPrimary : .primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, PinSpacing.md)
                            .padding(.vertical, PinSpacing.sm)
                            .background(selectedMapStyle == style ? Color.pinPrimary.opacity(0.1) : Color.clear)
                        }
                        
                        if style != MapStyleType.allCases.last {
                            Divider()
                        }
                    }
                }
                .background(.ultraThinMaterial)
                .cornerRadius(10)
                .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
                .frame(width: 100)
            } else {
                // 收起状态 - 只显示图标按钮
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showMapStylePicker = true
                    }
                } label: {
                    Image(systemName: "square.stack.3d.up")
                        .font(.title3)
                        .foregroundColor(.primary)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
                }
            }
        }
    }
}

// MARK: - Stat Item
private struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: PinSpacing.xs) {
            Image(systemName: icon)
                .foregroundColor(.pinMarkerDefault)
            Text(value)
                .font(.pinBodyBold)
                .foregroundColor(.white)
            Text(label)
                .font(.pinCaption)
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

#Preview {
    GlobeView()
}
