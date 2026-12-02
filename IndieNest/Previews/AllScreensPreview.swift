//
//  AllScreensPreview.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  "รวม Preview ทุกหน้าของแอป" ไว้ในไฟล์เดียว
//  เปิดไฟล์นี้ แล้วดู Canvas ด้านขวา (⌥⌘↩) → กดแท็บด้านบน Canvas เพื่อสลับดูทีละหน้า
//  ไฟล์นี้ใช้ดูอย่างเดียว ไม่มีผลกับแอปจริง
//
//  เพิ่มหน้าใหม่: ก๊อป #Preview อันไหนก็ได้ด้านล่าง แล้วเปลี่ยนชื่อและหน้าจอ
//  (หน้าของโดจิ เช่น HomeFeedView, GameDetailView ให้มาเพิ่มที่นี่ได้เลย)
//

import SwiftUI

// ฟังก์ชันช่วย: สร้าง AuthManager ที่ "ล็อกอินไว้แล้ว" สำหรับ Preview
// username = nil → ยังไม่ล็อกอิน
// ใช้ที่เก็บค่าใหม่ทุกครั้ง จะได้ไม่ปนกับแอปจริง
@MainActor
func previewAuth(_ username: String? = nil) -> AuthManager {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    if let username {
        _ = auth.login(usernameOrEmail: username, password: "test1234")
    }
    return auth
}

// ======================================================================
// 1. เข้าสู่ระบบ
// ======================================================================

#Preview("1. Login") {
    LoginView()
        .environment(previewAuth())
}

#Preview("2. สมัครสมาชิก") {
    NavigationStack { RegisterView() }
        .environment(previewAuth())
}

// ======================================================================
// 2. หน้าหลัก (ตอนนี้ยังเป็นหน้าชั่วคราว รอโดจิทำ MainTabView)
// ======================================================================

#Preview("3. หน้าหลัก (player1)") {
    RootView()
        .environment(previewAuth("player1"))
}

// ======================================================================
// 3. โปรไฟล์
// ======================================================================

#Preview("4. โปรไฟล์ – Player") {
    ProfileView()
        .environment(previewAuth("player1"))
}

#Preview("5. โปรไฟล์ – Developer") {
    ProfileView()
        .environment(previewAuth("dev1"))
}

#Preview("6. เกมของฉัน (dev1)") {
    NavigationStack { MyGamesView() }
        .environment(previewAuth("dev1"))
}

#Preview("7. โพสต์เกมใหม่") {
    CreateGameView()
        .environment(previewAuth("dev1"))
}

// ======================================================================
// 4. เกมที่บันทึกไว้
// ======================================================================

#Preview("8. เกมที่บันทึกไว้ (player1)") {
    NavigationStack { BookmarksView() }
        .environment(previewAuth("player1"))
}

#Preview("9. เกมที่บันทึกไว้ – ว่าง (player3)") {
    NavigationStack { BookmarksView() }
        .environment(previewAuth("player3"))
}

// ======================================================================
// 5. สำหรับนักพัฒนา
// ======================================================================

#Preview("10. ดูข้อมูลในฐานข้อมูล") {
    DatabaseTestView()
}
