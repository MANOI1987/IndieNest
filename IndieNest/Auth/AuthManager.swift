//
//  AuthManager.swift
//  IndieNest
//
//  จำว่าตอนนี้ใครล็อกอินอยู่ + ทำ Login / Register / Logout
//  ทุกหน้าจอดึงไปใช้ได้ด้วย  @Environment(AuthManager.self) var auth
//
//  ตัวอย่าง:
//      auth.currentUser?.username   // ชื่อคนที่ล็อกอินอยู่ (nil = ยังไม่ล็อกอิน)
//      auth.currentUser?.id         // ใช้ส่งให้ DatabaseManager เช่น saveReview(userId:)
//      auth.isDeveloper             // true ถ้าเป็น developer
//

import Foundation
import Observation

@Observable
class AuthManager {

    // คนที่ล็อกอินอยู่ (nil = ยังไม่ได้ล็อกอิน)
    // เมื่อค่านี้เปลี่ยน หน้าจอจะอัปเดตเองอัตโนมัติ
    var currentUser: User?

    var isLoggedIn: Bool { currentUser != nil }
    var isDeveloper: Bool { currentUser?.role == "developer" }

    private let db: DatabaseManager
    private let defaults: UserDefaults
    private let savedUserKey = "loggedInUserId"   // ชื่อที่ใช้จำ user id ไว้ในเครื่อง

    init(db: DatabaseManager = DatabaseManager.shared, defaults: UserDefaults = .standard) {
        self.db = db
        self.defaults = defaults

        // เปิดแอปใหม่: ถ้าเคยล็อกอินค้างไว้ ให้ดึงข้อมูลคนนั้นกลับมา
        let savedId = defaults.integer(forKey: savedUserKey)
        if savedId != 0 {
            currentUser = try? db.fetchUser(id: Int64(savedId))
        }
    }

    // ล็อกอิน: คืนค่าข้อความ error ถ้าไม่สำเร็จ, คืนค่า nil ถ้าสำเร็จ
    func login(usernameOrEmail: String, password: String) -> String? {
        if usernameOrEmail.isEmpty || password.isEmpty {
            return "กรุณากรอกชื่อผู้ใช้และรหัสผ่าน"
        }
        do {
            if let user = try db.login(usernameOrEmail: usernameOrEmail, password: password) {
                saveLogin(user)
                return nil
            } else {
                return "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง"
            }
        } catch {
            return error.localizedDescription
        }
    }

    // สมัครสมาชิก แล้วล็อกอินให้เลย
    // role = "player" หรือ "developer"
    func register(username: String, email: String, password: String,
                  confirmPassword: String, role: String) -> String? {
        if password != confirmPassword {
            return "รหัสผ่านทั้งสองช่องไม่ตรงกัน"
        }
        if !email.contains("@") {
            return "รูปแบบอีเมลไม่ถูกต้อง"
        }
        do {
            let user = try db.register(username: username, email: email,
                                       password: password, role: role)
            saveLogin(user)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    // ออกจากระบบ
    func logout() {
        currentUser = nil
        defaults.removeObject(forKey: savedUserKey)
    }

    // จำคนที่ล็อกอินไว้ ปิดแอปแล้วเปิดใหม่ก็ยังล็อกอินอยู่
    private func saveLogin(_ user: User) {
        currentUser = user
        defaults.set(Int(user.id ?? 0), forKey: savedUserKey)
    }
}
