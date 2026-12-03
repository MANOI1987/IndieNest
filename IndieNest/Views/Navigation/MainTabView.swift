//
//  MainTabView.swift
//  IndieNest
//
//  Created by kanisorn on 2/12/2569 BE.
//
//  เมนูล่าง 5 แท็บ: Home, Explore, Hidden Gems, Bookmarks, Profile
//

import SwiftUI

struct MainTabView: View {

    var body: some View {

        TabView {

            // MARK: - Home

            NavigationStack {
                HomeFeedView()
                    .navigationTitle("IndieNest")
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            // MARK: - Explore

            NavigationStack {
                ExploreView()
            }
            .tabItem {
                Label("Explore", systemImage: "magnifyingglass")
            }

            // MARK: - Hidden Gems

            NavigationStack {
                HiddenGemsView()
            }
            .tabItem {
                Label("Gems", systemImage: "diamond.fill")
            }

            // MARK: - Bookmarks
            // BookmarksView ไม่มี NavigationStack ของตัวเอง → ใส่ให้ที่นี่

            NavigationStack {
                BookmarksView()
            }
            .tabItem {
                Label("Saved", systemImage: "bookmark")
            }

            // MARK: - Profile
            // ProfileView มี NavigationStack อยู่แล้ว → ไม่ต้องครอบซ้ำ

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
        .tint(AppTheme.primary)
    }
}

// Bookmarks และ Profile ต้องรู้ว่าใครล็อกอินอยู่ → ส่ง AuthManager ที่ล็อกอินแล้วเข้าไป
#Preview {
    MainTabView()
        .environment(previewAuth("player1"))
}
