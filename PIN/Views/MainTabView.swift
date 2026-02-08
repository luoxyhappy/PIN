//
//  MainTabView.swift
//  PIN
//
//  Created by 罗向阳 on 2026/2/4.
//

import SwiftUI

/// 主标签视图 - 使用系统原生TabView
struct MainTabView: View {
    @State private var selectedTab: Int = 0
    @StateObject private var pinRepository = SharedPinRepository()
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GlobeView()
                .environmentObject(pinRepository)
                .tabItem {
                    Label("首页", systemImage: "globe.asia.australia")
                }
                .tag(0)
            
            ExploreView()
                .tabItem {
                    Label("探索", systemImage: "safari")
                }
                .tag(1)
            
            ProfileView()
                .environmentObject(pinRepository)
                .tabItem {
                    Label("我的", systemImage: "person")
                }
                .tag(2)
        }
    }
}

#Preview {
    MainTabView()
}
