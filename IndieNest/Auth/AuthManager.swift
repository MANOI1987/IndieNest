//
//  AuthManager.swift
//  IndieNest
//
//  หน้าที่ของไฟล์นี้:
//  "ผู้จัดการการเข้าสู่ระบบ" ของทั้งแอป มี 4 งาน
//    1. จำว่าตอนนี้ใครล็อกอินอยู่ (currentUser)
//    2. Login     – เช็กชื่อ/รหัสผ่านกับฐานข้อมูล
//    3. Register  – สมัครสมาชิกใหม่ แล้วล็อกอินให้เลย
//    4. Logout    – ออกจากระบบ
//
//  ทุกหน้าจอเรียกใช้ได้ด้วย  @Environment(AuthManager.self) var auth
//      auth.currentUser?.username   → ชื่อคนที่ล็อกอินอยู่ (nil = ยังไม่ล็อกอิน)
//      auth.currentUser?.id         → เลข user_id ใช้ส่งให้ DatabaseManager
//      auth.isDeveloper             → true ถ้าเป็น developer
//

import Foundation      // ชุดคำสั่งพื้นฐานของ Swift เช่น UserDefaults (ที่เก็บค่าเล็กๆ ในเครื่อง)
import Observation     // ใช้ @Observable ให้หน้าจออัปเดตเองเมื่อข้อมูลเปลี่ยน

// @Observable = เมื่อค่าใน class นี้เปลี่ยน (เช่น currentUser) ทุกหน้าจอที่ใช้ค่านี้จะวาดใหม่เอง
@Observable
class AuthManager {

    // MARK: - ข้อมูลที่หน้าจออ่านได้

    // คนที่ล็อกอินอยู่ตอนนี้
    // ใส่ ? (Optional) เพราะอาจยังไม่มีใครล็อกอิน → ค่าเป็น nil
    var currentUser: User?

    // ล็อกอินอยู่ไหม: ถ้า currentUser ไม่ใช่ nil แปลว่าล็อกอินแล้ว
    var isLoggedIn: Bool { currentUser != nil }

    // เป็น developer ไหม: ดูจากคอลัมน์ role ในตาราง users
    var isDeveloper: Bool { currentUser?.role == "developer" }

    // MARK: - ของที่ใช้ภายใน class นี้เท่านั้น (private = ไฟล์อื่นมองไม่เห็น)

    private let db: DatabaseManager               // ตัวคุยกับฐานข้อมูล
    private let defaults: UserDefaults            // ที่เก็บค่าเล็กๆ ในเครื่อง (ปิดแอปแล้วยังอยู่)
    private let savedUserKey = "loggedInUserId"   // ชื่อ "ลิ้นชัก" ที่ใช้เก็บ user_id ของคนที่ล็อกอิน

    // MARK: - init (ทำงานครั้งเดียวตอนสร้าง AuthManager = ตอนเปิดแอป)

    // ค่าเริ่มต้น (= DatabaseManager.shared, = .standard) ใช้ตอนรันแอปจริง
    // ตอนเขียนเทส เราส่งฐานข้อมูลสำเนาเข้ามาแทน จะได้ไม่ไปแก้ข้อมูลจริง
    init(db: DatabaseManager = DatabaseManager.shared, defaults: UserDefaults = .standard) {
        self.db = db                  // เก็บตัวคุยฐานข้อมูลไว้ใช้
        self.defaults = defaults      // เก็บที่เก็บค่าไว้ใช้

        // เปิดแอปใหม่: ดูว่าเคยจำ user_id ไว้ไหม
        let savedId = defaults.integer(forKey: savedUserKey)   // ถ้าไม่เคยจำไว้ จะได้ 0
        if savedId != 0 {
            // เคยล็อกอินค้างไว้ → ไปดึงข้อมูลคนนั้นจากฐานข้อมูลกลับมา (ไม่ต้องล็อกอินใหม่)
            // try? = ถ้าเกิด error ให้ได้ nil แทน แอปจะไม่ค้าง
            currentUser = try? db.fetchUser(id: Int64(savedId))
        }
    }

    // MARK: - Login

    // ล็อกอิน
    // คืนค่า String? :  nil = สำเร็จ,  มีข้อความ = ไม่สำเร็จ (เอาข้อความไปโชว์บนหน้าจอได้เลย)
    func login(usernameOrEmail: String, password: String) -> String? {
        // 1) เช็กว่ากรอกครบไหม
        if usernameOrEmail.isEmpty || password.isEmpty {
            return "กรุณากรอกชื่อผู้ใช้และรหัสผ่าน"
        }
        // do { try ... } catch { ... } = ลองทำ ถ้าเกิด error ให้ไปทำในส่วน catch
        do {
            // 2) ให้ DatabaseManager หาผู้ใช้ที่ชื่อ/อีเมล และรหัสผ่านตรงกัน
            //    if let = ถ้าเจอ (ไม่ใช่ nil) ให้เก็บไว้ในตัวแปร user
            if let user = try db.login(usernameOrEmail: usernameOrEmail, password: password) {
                saveLogin(user)     // 3) เจอ → จำไว้ว่าคนนี้ล็อกอินแล้ว
                return nil          //    nil = สำเร็จ
            } else {
                return "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง"   // ไม่เจอ = ชื่อหรือรหัสผิด
            }
        } catch {
            // ฐานข้อมูลมีปัญหา → ส่งข้อความ error กลับไป
            return error.localizedDescription
        }
    }

    // MARK: - Register

    // สมัครสมาชิก แล้วล็อกอินให้เลย
    // role = "player" หรือ "developer"
    func register(username: String, email: String, password: String,
                  confirmPassword: String, role: String) -> String? {
        // 1) รหัสผ่าน 2 ช่องต้องตรงกัน
        if password != confirmPassword {
            return "รหัสผ่านทั้งสองช่องไม่ตรงกัน"
        }
        // 2) อีเมลต้องมี @
        if !email.contains("@") {
            return "รูปแบบอีเมลไม่ถูกต้อง"
        }
        do {
            // 3) บันทึกผู้ใช้ใหม่ลงฐานข้อมูล
            //    (DatabaseManager เช็กชื่อ/อีเมลซ้ำ และแปลงรหัสผ่านเป็น hash ให้แล้ว)
            let user = try db.register(username: username, email: email,
                                       password: password, role: role)
            saveLogin(user)     // 4) สมัครเสร็จ → ล็อกอินให้เลย
            return nil
        } catch {
            // เช่น "ชื่อผู้ใช้นี้มีคนใช้แล้ว" (ข้อความมาจาก AppError ใน DatabaseManager)
            return error.localizedDescription
        }
    }

    // MARK: - Logout

    // ออกจากระบบ
    func logout() {
        currentUser = nil                                // ลืมว่าใครล็อกอิน → แอปกลับไปหน้า Login เอง
        defaults.removeObject(forKey: savedUserKey)      // ลบ user_id ที่จำไว้ในเครื่อง
    }

    // MARK: - ฟังก์ชันช่วย (ใช้ภายในไฟล์นี้)

    // จำคนที่ล็อกอินไว้ ปิดแอปแล้วเปิดใหม่ก็ยังล็อกอินอยู่
    private func saveLogin(_ user: User) {
        currentUser = user                                       // หน้าจอเปลี่ยนไปหน้าหลักทันที (เพราะ @Observable)
        defaults.set(Int(user.id ?? 0), forKey: savedUserKey)    // เก็บ user_id ลงเครื่อง
    }
}
