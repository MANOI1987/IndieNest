//
//  IndieNestApp.swift
//  IndieNest
//
//  Created by kanisorn on 1/12/2569 BE.
//
//  หน้าที่ของไฟล์นี้: "จุดเริ่มต้นของแอป" (ทำงานเป็นไฟล์แรกเมื่อเปิดแอป)
//  ตัดสินใจว่าจะโชว์หน้าไหนก่อน:
//      ยังไม่ล็อกอิน → หน้า Login
//      ล็อกอินแล้ว   → หน้าหลัก
//

import SwiftUI

// @main = บอก iOS ว่าแอปเริ่มทำงานที่นี่
@main
struct IndieNestApp: App {

    // สร้าง AuthManager 1 ตัว ใช้ร่วมกันทั้งแอป
    // @State = ให้แอปเก็บตัวนี้ไว้ตลอด ไม่สร้างใหม่ทุกครั้งที่หน้าจอวาดใหม่
    @State private var auth = AuthManager()

    var body: some Scene {
        // WindowGroup = หน้าต่างหลักของแอป
        WindowGroup {
            RootView()      // หน้าแรกของแอป (อยู่ด้านล่างไฟล์นี้)
                .tint(AppTheme.primary)     // สีธีมทั้งแอป: แท็บที่เลือก, ปุ่ม Back, ลิงก์, ปุ่มทั่วไป
        }
        // ส่ง auth ให้ทุกหน้าจอในแอปใช้ได้ (หน้าไหนก็เรียก @Environment(AuthManager.self) ได้)
        .environment(auth)
    }
}

// RootView = หน้าแรกสุดของแอป เลือกว่าจะโชว์หน้าไหนตามสถานะการล็อกอิน
// (แยกออกมาเป็น View เพื่อให้ดูตัวอย่างใน Canvas ด้านขวาได้)
struct RootView: View {
    @Environment(AuthManager.self) private var auth

    var body: some View {
        // auth เป็น @Observable → พอล็อกอิน/ออกจากระบบ ตรงนี้จะสลับหน้าเองทันที
        if auth.isLoggedIn {
            // ล็อกอินแล้ว → เมนูล่าง 5 แท็บ (ContentView → MainTabView)
            ContentView()
        } else {
            // ยังไม่ล็อกอิน → หน้า Login
            LoginView()
        }
    }
}

// ตัวอย่างใน Canvas ด้านขวา: เห็นแอปเหมือนเปิดจริง (ใช้ข้อมูลจาก test.db)
// ใน Canvas กดปุ่ม ▶︎ ใต้จอ เพื่อลองพิมพ์ล็อกอินได้ (player1 / test1234)
#Preview("แอป IndieNest") {
    RootView()
        // ใช้ที่เก็บค่าใหม่ทุกครั้ง → Preview เริ่มที่หน้า Login เสมอ
        .environment(previewAuth())
}
