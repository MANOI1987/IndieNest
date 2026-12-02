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
            // ล็อกอินแล้ว → หน้าหลัก (โดจิจะเปลี่ยน ContentView เป็น MainTabView)
            ContentView()
                // วางแถบไว้ด้านบนของหน้าจอ
                .safeAreaInset(edge: .top) {
                    LoggedInBar()   // แถบชั่วคราว: เปิดหน้า Profile ได้ จนกว่าโดจิจะทำเมนูล่าง (MainTabView)
                }
        } else {
            // ยังไม่ล็อกอิน → หน้า Login
            LoginView()
        }
    }
}

// แถบด้านบน (ชั่วคราว): บอกว่าใครล็อกอินอยู่ + ปุ่มเปิดหน้าโปรไฟล์
// พอโดจิทำ MainTabView (มีแท็บ Profile) เสร็จ ให้ลบแถบนี้ทิ้งได้เลย
struct LoggedInBar: View {
    @Environment(AuthManager.self) private var auth
    @State private var showProfile = false      // true = เปิดหน้าโปรไฟล์

    var body: some View {
        // HStack = เรียงของจากซ้ายไปขวา
        HStack {
            // ชื่อผู้ใช้และบทบาท เช่น "👋 player1 (player)"
            // ?? "" = ถ้าไม่มีค่า (nil) ให้แสดงเป็นข้อความว่าง
            Text("👋 \(auth.currentUser?.username ?? "") (\(auth.currentUser?.role ?? ""))")
            Spacer()    // ดันปุ่มไปชิดขวา
            Button {
                showProfile = true
            } label: {
                Label("โปรไฟล์", systemImage: "person.crop.circle")
            }
        }
        // เปิดหน้าโปรไฟล์แบบเลื่อนขึ้นจากด้านล่าง (ออกจากระบบได้ในหน้านั้น)
        .sheet(isPresented: $showProfile) {
            ProfileView()
        }
        .font(.footnote)
        .padding(.horizontal)       // เว้นซ้ายขวา
        .padding(.vertical, 8)      // เว้นบนล่าง
        .background(.bar)           // พื้นหลังแบบแถบเมนูของ iOS
    }
}

// ตัวอย่างใน Canvas ด้านขวา: เห็นแอปเหมือนเปิดจริง (ใช้ข้อมูลจาก test.db)
// ใน Canvas กดปุ่ม ▶︎ ใต้จอ เพื่อลองพิมพ์ล็อกอินได้ (player1 / test1234)
#Preview("แอป IndieNest") {
    RootView()
        // ใช้ที่เก็บค่าใหม่ทุกครั้ง → Preview เริ่มที่หน้า Login เสมอ
        .environment(AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!))
}
