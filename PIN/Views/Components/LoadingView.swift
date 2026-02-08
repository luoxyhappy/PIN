//
//  LoadingView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 加载指示器视图
struct LoadingView: View {
    var message: String = "加载中..."
    
    var body: some View {
        VStack(spacing: PinSpacing.md) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.pinPrimary)
            
            Text(message)
                .font(.pinCaption)
                .foregroundColor(.pinTextSecondary)
        }
        .padding(PinSpacing.lg)
        .background(.ultraThinMaterial)
        .cornerRadius(PinCornerRadius.lg)
    }
}

/// 全屏加载遮罩
struct LoadingOverlay: View {
    let isLoading: Bool
    var message: String = "加载中..."
    
    var body: some View {
        if isLoading {
            ZStack {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                
                LoadingView(message: message)
            }
            .transition(.opacity)
        }
    }
}

/// 加载按钮
struct LoadingButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: PinSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
                Text(isLoading ? "处理中..." : title)
                    .font(.pinButton)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, PinSpacing.md)
            .background(isLoading ? Color.pinTextSecondary : Color.pinPrimary)
            .cornerRadius(PinCornerRadius.lg)
        }
        .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: 30) {
        LoadingView()
        
        LoadingButton(title: "保存", isLoading: false) {}
        LoadingButton(title: "保存", isLoading: true) {}
    }
    .padding()
}
