//
//  MainTabView.swift
//  IndieNest
//
//  Created by kanisorn on 2/12/2569 BE.
//

import Foundation

import SwiftUI

struct MainTabView: View {

    var body: some View {

        TabView {

            // MARK: - Home

            NavigationStack {
                TabPlaceholderView(
                    title: "Home",
                    message: "Discover Indie Games",
                    icon: "house"
                )
                .navigationTitle("IndieNest")
            }
            .tabItem {
                Label("Home", systemImage: "house")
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

            NavigationStack {
                TabPlaceholderView(
                    title: "Bookmarks",
                    message: "Your saved games",
                    icon: "bookmark"
                )
                .navigationTitle("Bookmarks")
            }
            .tabItem {
                Label("Saved", systemImage: "bookmark")
            }


            // MARK: - Profile

            NavigationStack {
                TabPlaceholderView(
                    title: "Profile",
                    message: "Manage your account",
                    icon: "person"
                )
                .navigationTitle("Profile")
            }
            .tabItem {
                Label("Profile", systemImage: "person")
            }

        }
        .tint(.blue)
    }
}


// MARK: - Placeholder View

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


#Preview {
    MainTabView()
}
