//
//  AddPinSheet.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI
import CoreLocation

/// 添加钉子弹窗
struct AddPinSheet: View {
    let coordinate: (lat: Double, lon: Double)?
    @ObservedObject var locationService: LocationService
    let onSave: (String, CLLocationCoordinate2D?) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var placeName: String = ""
    @State private var content: String = ""
    @State private var isLoadingLocation: Bool = false
    @State private var resolvedAddress: String?
    @State private var selectedImages: [UIImage] = []
    @State private var showImagePicker: Bool = false
    
    private var currentCoordinate: CLLocationCoordinate2D? {
        if let coord = coordinate {
            return CLLocationCoordinate2D(latitude: coord.lat, longitude: coord.lon)
        }
        return locationService.currentCoordinate
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PinSpacing.lg) {
                    // 位置信息
                    locationSection
                    
                    // 地点名称
                    VStack(alignment: .leading, spacing: PinSpacing.sm) {
                        Text("地点名称")
                            .font(.pinBodyBold)
                            .foregroundColor(.pinTextPrimary)
                        
                        TextField("例如：东京塔", text: $placeName)
                            .textFieldStyle(.roundedBorder)
                            .font(.pinBody)
                    }
                    
                    // 记录内容
                    VStack(alignment: .leading, spacing: PinSpacing.sm) {
                        Text("记录（可选）")
                            .font(.pinBodyBold)
                            .foregroundColor(.pinTextPrimary)
                        
                        TextEditor(text: $content)
                            .frame(minHeight: 100)
                            .padding(PinSpacing.sm)
                            .background(Color.pinBackground)
                            .cornerRadius(PinCornerRadius.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: PinCornerRadius.md)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        if content.isEmpty {
                            Text("写下这一刻的心情...")
                                .font(.pinBody)
                                .foregroundColor(.pinTextPlaceholder)
                                .padding(.horizontal, PinSpacing.md)
                                .padding(.top, -90)
                                .allowsHitTesting(false)
                        }
                    }
                    
                    // 照片上传
                    VStack(alignment: .leading, spacing: PinSpacing.sm) {
                        Text("添加照片（可选）")
                            .font(.pinBodyBold)
                            .foregroundColor(.pinTextPrimary)
                        
                        // 已选照片预览
                        if !selectedImages.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: PinSpacing.sm) {
                                    ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                                        ZStack(alignment: .topTrailing) {
                                            Image(uiImage: image)
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 80, height: 80)
                                                .cornerRadius(PinCornerRadius.md)
                                                .clipped()
                                            
                                            // 删除按钮
                                            Button {
                                                selectedImages.remove(at: index)
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(Color.black.opacity(0.5))
                                                    .clipShape(Circle())
                                            }
                                            .padding(4)
                                        }
                                    }
                                    
                                    // 添加更多按钮
                                    if selectedImages.count < 9 {
                                        Button {
                                            showImagePicker = true
                                        } label: {
                                            VStack(spacing: PinSpacing.xs) {
                                                Image(systemName: "plus")
                                                    .font(.title2)
                                            }
                                            .foregroundColor(.pinPrimary)
                                            .frame(width: 80, height: 80)
                                            .background(Color.pinPrimary.opacity(0.1))
                                            .cornerRadius(PinCornerRadius.md)
                                        }
                                    }
                                }
                            }
                        } else {
                            // 空状态 - 选择照片按钮
                            Button {
                                showImagePicker = true
                            } label: {
                                HStack {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.title2)
                                    Text("选择照片")
                                        .font(.pinBody)
                                }
                                .foregroundColor(.pinPrimary)
                                .padding(PinSpacing.md)
                                .frame(maxWidth: .infinity)
                                .background(Color.pinPrimary.opacity(0.1))
                                .cornerRadius(PinCornerRadius.md)
                            }
                        }
                    }
                }
                .padding(PinSpacing.md)
            }
            .navigationTitle("打钉子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        savePin()
                    }
                    .disabled(placeName.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            loadLocationInfo()
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImages: $selectedImages, maxSelection: 9 - selectedImages.count)
        }
    }
    
    // MARK: - Location Section
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: PinSpacing.sm) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.pinPrimary)
                Text("位置")
                    .font(.pinBodyBold)
                    .foregroundColor(.pinTextPrimary)
                
                Spacer()
                
                if isLoadingLocation {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            if let coord = currentCoordinate {
                VStack(alignment: .leading, spacing: PinSpacing.xs) {
                    if let address = resolvedAddress {
                        Text(address)
                            .font(.pinBody)
                            .foregroundColor(.pinTextPrimary)
                    }
                    
                    Text("经度: \(coord.longitude, specifier: "%.4f")  纬度: \(coord.latitude, specifier: "%.4f")")
                        .font(.pinSmall)
                        .foregroundColor(.pinTextSecondary)
                }
                .padding(PinSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.pinBackground)
                .cornerRadius(PinCornerRadius.md)
            } else {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.pinWarning)
                    Text("无法获取位置，请手动输入")
                        .font(.pinCaption)
                        .foregroundColor(.pinTextSecondary)
                }
                .padding(PinSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.pinWarning.opacity(0.1))
                .cornerRadius(PinCornerRadius.md)
            }
        }
    }
    
    // MARK: - Methods
    private func loadLocationInfo() {
        guard let coord = currentCoordinate else { return }
        
        isLoadingLocation = true
        Task {
            if let address = await locationService.reverseGeocode(coord) {
                resolvedAddress = address
                if placeName.isEmpty {
                    // 自动填充地点名称的第一部分
                    placeName = address.components(separatedBy: ",").first ?? ""
                }
            }
            isLoadingLocation = false
        }
    }
    
    private func savePin() {
        guard !placeName.isEmpty else { return }
        onSave(placeName, currentCoordinate)
        dismiss()
    }
}

#Preview {
    AddPinSheet(
        coordinate: (35.6586, 139.7454),
        locationService: LocationService()
    ) { _, _ in }
}
