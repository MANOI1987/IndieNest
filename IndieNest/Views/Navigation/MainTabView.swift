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
                TabPlaceholderView(
                    title: "Explore",
                    message: "Search and discover games",
                    icon: "magnifyingglass"
                )
                .navigationTitle("Explore")
            }
            .tabItem {
                Label("Explore", systemImage: "magnifyingglass")
            }

            // MARK: - Hidden Gems

            NavigationStack {
                TabPlaceholderView(
                    title: "Hidden Gems",
                    message: "Discover underrated games",
                    icon: "diamond.fill"
                )
                .navigationTitle("Hidden Gems")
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
        .tint(.blue)
    }
}

// MARK: - Placeholder View (ใช้ชั่วคราวกับแท็บที่ยังไม่มีหน้าจริง)

private struct TabPlaceholderView: View {

    let title: String
    let message: String
    let icon: String

    var body: some View {

        VStack(spacing: 12) {

            Image(systemName: icon)
                .font(.system(size: 45))
                .foregroundStyle(.blue)

            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
    }
}

// Bookmarks และ Profile ต้องรู้ว่าใครล็อกอินอยู่ → ส่ง AuthManager ที่ล็อกอินแล้วเข้าไป
#Preview {
    MainTabView()
        .environment(previewAuth("player1"))
}
