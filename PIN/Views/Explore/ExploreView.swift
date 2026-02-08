//
//  ExploreView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 探索视图（第一期占位，后续开发）
struct ExploreView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: PinSpacing.lg) {
                Spacer()
                
                Image(systemName: "safari")
                    .font(.system(size: 60))
                    .foregroundColor(.pinPrimary)
                
                Text("探索功能")
                    .font(.pinTitle)
                    .foregroundColor(.pinTextPrimary)
                
                Text("发现其他旅行者的精彩足迹")
                    .font(.pinBody)
                    .foregroundColor(.pinTextSecondary)
                
                Text("即将推出...")
                    .font(.pinCaption)
                    .foregroundColor(.pinTextPlaceholder)
                    .padding(.top, PinSpacing.md)
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(Color.pinBackground)
            .navigationTitle("探索")
        }
    }
}

#Preview {
    ExploreView()
}
