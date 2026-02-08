//
//  ImagePicker.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI
import PhotosUI

/// 图片选择器
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]
    var maxSelection: Int = 9
    var onComplete: (() -> Void)?
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.selectionLimit = maxSelection
        config.filter = .images
        config.preferredAssetRepresentationMode = .current
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard !results.isEmpty else {
                parent.onComplete?()
                return
            }
            
            var images: [UIImage] = []
            let group = DispatchGroup()
            
            for result in results {
                group.enter()
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                    if let image = object as? UIImage {
                        images.append(image)
                    }
                    group.leave()
                }
            }
            
            group.notify(queue: .main) { [weak self] in
                self?.parent.selectedImages = images
                self?.parent.onComplete?()
            }
        }
    }
}

/// 图片选择按钮组件
struct ImagePickerButton: View {
    @Binding var selectedImages: [UIImage]
    var maxSelection: Int = 9
    
    @State private var showPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: PinSpacing.sm) {
            // 已选图片预览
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
                                
                                // 删除按钮
                                Button {
                                    selectedImages.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.white)
                                        .background(Color.black.opacity(0.5))
                                        .clipShape(Circle())
                                }
                                .padding(2)
                            }
                        }
                        
                        // 添加更多按钮
                        if selectedImages.count < maxSelection {
                            addMoreButton
                        }
                    }
                }
            } else {
                // 空状态
                addMoreButton
            }
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker(selectedImages: $selectedImages, maxSelection: maxSelection - selectedImages.count)
        }
    }
    
    private var addMoreButton: some View {
        Button {
            showPicker = true
        } label: {
            VStack(spacing: PinSpacing.xs) {
                Image(systemName: "photo.badge.plus")
                    .font(.title2)
                Text("添加照片")
                    .font(.pinSmall)
            }
            .foregroundColor(.pinPrimary)
            .frame(width: 80, height: 80)
            .background(Color.pinPrimary.opacity(0.1))
            .cornerRadius(PinCornerRadius.md)
        }
    }
}

#Preview {
    @State var images: [UIImage] = []
    return ImagePickerButton(selectedImages: $images)
        .padding()
}
