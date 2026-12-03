//
//  ContentView.swift
//  IndieNest
//
//  Created by kanisorn on 1/12/2569 BE.
//
//  หน้าหลักหลังล็อกอิน = เมนูล่าง 5 แท็บ (MainTabView)
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        MainTabView()
    }
}

// MainTabView มีแท็บ Bookmarks/Profile ที่ต้องรู้ว่าใครล็อกอิน → ส่ง AuthManager ให้ Preview
#Preview {
    ContentView()
        .environment(previewAuth("player1"))
}
