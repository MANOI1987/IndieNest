//
//  IndieNestApp.swift
//  IndieNest
//
//  Created by kanisorn on 1/12/2569 BE.
//

import SwiftUI

@main
struct IndieNestApp: App {
    // ตัวจำว่าใครล็อกอินอยู่ ใช้ร่วมกันทั้งแอป
    @State private var auth = AuthManager()

    var body: some Scene {
        WindowGroup {
            if auth.isLoggedIn {
                // ล็อกอินแล้ว → หน้าหลัก (โดจิจะเปลี่ยน ContentView เป็น MainTabView)
                ContentView()
                    .safeAreaInset(edge: .top) {
                        LoggedInBar()   // แถบชั่วคราว ไว้ทดสอบ Logout จนกว่าหน้า Profile (#3) จะเสร็จ
                    }
            } else {
                // ยังไม่ล็อกอิน → หน้า Login
                LoginView()
            }
        }
        .environment(auth)
    }
}

// แถบด้านบน: บอกว่าใครล็อกอินอยู่ + ปุ่มออกจากระบบ
struct LoggedInBar: View {
    @Environment(AuthManager.self) private var auth

    var body: some View {
        HStack {
            Text("👋 \(auth.currentUser?.username ?? "") (\(auth.currentUser?.role ?? ""))")
            Spacer()
            Button("ออกจากระบบ") {
                auth.logout()
            }
            .foregroundStyle(.red)
        }
        .font(.footnote)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }
}
