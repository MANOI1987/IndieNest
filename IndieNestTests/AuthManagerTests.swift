//
//  AuthManagerTests.swift
//  IndieNestTests
//
//  ทดสอบ Login / Register / Logout / จำผู้ใช้ไว้ตอนเปิดแอปใหม่
//

import Foundation
import Testing
@testable import IndieNest

@MainActor
struct AuthManagerTests {

    // ใช้สำเนา test.db + ที่เก็บค่าแยกต่างหาก จะได้ไม่ปนกับแอปจริง
    let db: DatabaseManager
    let defaults: UserDefaults

    init() throws {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("auth-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        db = try DatabaseManager(path: copy.path)
        defaults = UserDefaults(suiteName: "auth-test-\(UUID().uuidString)")!
    }

    @Test func loginSuccess() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "player1", password: "test1234") == nil)
        #expect(auth.isLoggedIn)
        #expect(auth.currentUser?.username == "player1")
        #expect(auth.isDeveloper == false)
    }

    @Test func loginWrongPassword() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "player1", password: "wrong") == "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง")
        #expect(auth.isLoggedIn == false)
    }

    @Test func loginEmptyFields() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "", password: "") == "กรุณากรอกชื่อผู้ใช้และรหัสผ่าน")
    }

    @Test func developerLogin() {
        let auth = AuthManager(db: db, defaults: defaults)
        #expect(auth.login(usernameOrEmail: "dev1@test.com", password: "test1234") == nil)
        #expect(auth.isDeveloper)
    }

    @Test func registerThenLoggedIn() {
        let auth = AuthManager(db: db, defaults: defaults)
        let error = auth.register(username: "newdev", email: "newdev@test.com",
                                  password: "1234", confirmPassword: "1234", role: "developer")
        #expect(error == nil)
        #expect(auth.currentUser?.username == "newdev")
        #expect(auth.isDeveloper)
    }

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
