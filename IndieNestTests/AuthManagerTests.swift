//
//  AuthManagerTests.swift
//  IndieNestTests
//
//  ไฟล์นี้คืออะไร:
//  "เทสอัตโนมัติ" ของระบบ Login — เช็กว่า Login / Register / Logout / จำผู้ใช้ ทำงานถูก
//  รันเทสใน Xcode: กด ⌘U
//
//    @Test        = เทส 1 ข้อ
//    #expect(...) = "คาดว่า..." ถ้าไม่จริง เทสไม่ผ่าน
//

import Foundation          // ชุดคำสั่งพื้นฐาน
import Testing             // ชุดคำสั่งเขียนเทสของ Apple
@testable import IndieNest // ดึงโค้ดของแอปมาทดสอบ

@MainActor
struct AuthManagerTests {

    // ใช้สำเนา test.db + ที่เก็บค่าแยกต่างหาก จะได้ไม่ปนกับแอปจริง
    let db: DatabaseManager       // ฐานข้อมูลสำเนาสำหรับเทส
    let defaults: UserDefaults    // ที่เก็บค่าแยกสำหรับเทส (ไม่ปนกับแอปจริง)

    // init = เตรียมของก่อนเทสแต่ละข้อ (คัดลอก test.db + สร้างที่เก็บค่าใหม่)
    init() throws {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("auth-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        db = try DatabaseManager(path: copy.path)
        defaults = UserDefaults(suiteName: "auth-test-\(UUID().uuidString)")!
    }

    // เทส: ชื่อและรหัสถูก → ล็อกอินได้ และเป็น player
    @Test func loginSuccess() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "player1", password: "test1234") == nil)
        #expect(auth.isLoggedIn)
        #expect(auth.currentUser?.username == "player1")
        #expect(auth.isDeveloper == false)
    }

    // เทส: รหัสผิด → ได้ข้อความ error และยังไม่ล็อกอิน
    @Test func loginWrongPassword() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "player1", password: "wrong") == "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง")
        #expect(auth.isLoggedIn == false)
    }

    // เทส: ไม่กรอกอะไรเลย → ได้ข้อความให้กรอกให้ครบ
    @Test func loginEmptyFields() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "", password: "") == "กรุณากรอกชื่อผู้ใช้และรหัสผ่าน")
    }

    // เทส: ล็อกอินด้วยอีเมล developer → isDeveloper ต้องเป็น true
    @Test func developerLogin() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "dev1@test.com", password: "test1234") == nil)
        #expect(auth.isDeveloper)
    }

    // เทส: สมัครเสร็จ → ล็อกอินให้อัตโนมัติ
    @Test func registerThenLoggedIn() {
        let auth = AuthManager(db: db, defaults: defaults)
        let error = auth.register(username: "newdev", email: "newdev@test.com",
                                  password: "1234", confirmPassword: "1234", role: "developer")
        #expect(error == nil)
        #expect(auth.currentUser?.username == "newdev")
        #expect(auth.isDeveloper)
    }

    // เทส: รหัสไม่ตรงกัน / อีเมลไม่มี @ / ชื่อซ้ำ → สมัครไม่ได้
    @Test func registerErrors() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.register(username: "a", email: "a@test.com", password: "1",
                              confirmPassword: "2", role: "player") == "รหัสผ่านทั้งสองช่องไม่ตรงกัน")
        #expect(auth.register(username: "a", email: "notanemail", password: "1",
                              confirmPassword: "1", role: "player") == "รูปแบบอีเมลไม่ถูกต้อง")
        #expect(auth.register(username: "player1", email: "x@test.com", password: "1",
                              confirmPassword: "1", role: "player") == "ชื่อผู้ใช้นี้มีคนใช้แล้ว")
        #expect(auth.isLoggedIn == false)
    }

    // เทส: ปิดแล้วเปิดแอปใหม่ยังล็อกอินอยู่ และหลัง Logout ต้องไม่ล็อกอิน
    @Test func rememberLoginAndLogout() {
        let first = AuthManager(db: db, defaults: defaults)
        _ = first.login(usernameOrEmail: "player2", password: "test1234")

        // เปิดแอปใหม่ → ยังล็อกอินอยู่
        let reopened = AuthManager(db: db, defaults: defaults)
        #expect(reopened.currentUser?.username == "player2")

        // ออกจากระบบ แล้วเปิดแอปใหม่ → ต้องไม่ล็อกอิน
        reopened.logout()
        #expect(reopened.isLoggedIn == false)
        #expect(AuthManager(db: db, defaults: defaults).isLoggedIn == false)
    }
}
