//
//  User.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  "แบบฟอร์มข้อมูลผู้ใช้" 1 คน = ข้อมูล 1 แถวในตาราง users ของฐานข้อมูล
//  เวลาดึงผู้ใช้จากฐานข้อมูล จะได้ออกมาเป็น User แบบนี้
//

import Foundation   // ชุดคำสั่งพื้นฐาน (เช่น Date = วันเวลา)
import GRDB         // ไลบรารีที่ช่วยให้ Swift คุยกับฐานข้อมูล SQLite ได้ง่าย

// struct = กล่องเก็บข้อมูล 1 ชุด
// nonisolated     = ใช้ได้ทุกที่ ไม่จำกัดว่าต้องอยู่บนหน้าจอหลัก (GRDB อ่านข้อมูลอยู่เบื้องหลัง)
// Codable         = แปลงไป-กลับกับข้อมูลในฐานข้อมูลได้อัตโนมัติ
// Identifiable    = มี id ไว้แยกแต่ละคน (List บนหน้าจอใช้)
// FetchableRecord = "อ่าน" จากฐานข้อมูลได้
// MutablePersistableRecord = "บันทึก/แก้ไข/ลบ" ลงฐานข้อมูลได้
nonisolated struct User: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {

    // บอก GRDB ว่าข้อมูลนี้อยู่ในตารางชื่อ users
    static let databaseTableName = "users"

    // ---------- ข้อมูลแต่ละช่อง (ตรงกับคอลัมน์ในตาราง users) ----------
    var id: Int64?          // เลขประจำตัวผู้ใช้ (user_id) ใส่ ? เพราะคนที่ยังไม่บันทึกจะยังไม่มีเลข
    var username: String    // ชื่อผู้ใช้
    var email: String       // อีเมล
    var password: String    // รหัสผ่านที่แปลงเป็น hash แล้ว (ไม่ใช่รหัสจริง)
    var role: String        // บทบาท: "player" หรือ "developer"
    var createdAt: Date?    // วันเวลาที่สมัคร

    // CodingKeys = ตารางจับคู่ชื่อ
    // ซ้าย = ชื่อตัวแปรใน Swift, ขวา = ชื่อคอลัมน์ในฐานข้อมูล
    // (ถ้าชื่อเหมือนกันอยู่แล้ว เช่น username ไม่ต้องเขียนฝั่งขวา)
    enum CodingKeys: String, CodingKey {
        case id = "user_id"                 // Swift ใช้ id    ↔ ฐานข้อมูลใช้ user_id
        case username
        case email
        case password
        case role
        case createdAt = "created_at"       // Swift ใช้ createdAt ↔ ฐานข้อมูลใช้ created_at
    }

    // ทำงานอัตโนมัติหลังบันทึกผู้ใช้ใหม่เสร็จ
    // ฐานข้อมูลจะสร้างเลข user_id ให้เอง → เอาเลขนั้นใส่กลับมาใน id
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

// ======================================================================
// DeveloperSummary: ข้อมูลสรุปของ Developer สำหรับแสดงในหน้า Explore Dev
//   = ชื่อ Developer + จำนวนเกมที่โพสต์ + คะแนนเฉลี่ย + จำนวนรีวิวทั้งหมด
//   ได้มาจากการ JOIN ตาราง users + games + reviews ใน DatabaseManager
// ======================================================================
nonisolated struct DeveloperSummary: Codable, Identifiable, FetchableRecord {

    var id: Int64               // เลขประจำตัว Developer (user_id)
    var username: String        // ชื่อ Developer
    var gameCount: Int          // จำนวนเกมที่โพสต์ทั้งหมด
    var averageRating: Double?  // คะแนนเฉลี่ยรวมทุกเกม (nil = ยังไม่มีรีวิว)
    var reviewCount: Int        // จำนวนรีวิวรวมทุกเกม

    // จับคู่ชื่อตัวแปร Swift ↔ ชื่อคอลัมน์ที่ได้จาก SQL ใน DatabaseManager
    enum CodingKeys: String, CodingKey {
        case id = "user_id"
        case username
        case gameCount = "game_count"
        case averageRating = "avg_rating"
        case reviewCount = "review_count"
    }

    // ตัวอักษรแรกของชื่อ (ตัวพิมพ์ใหญ่) สำหรับแสดงในวงกลมโปรไฟล์ เช่น "dev1" → "D"
    var firstLetter: String {
        String(username.prefix(1)).uppercased()
    }

    // คะแนนแบบข้อความ พร้อมเอาไปโชว์บนหน้าจอเลย
    // เช่น 4.5 → "4.5", ถ้ายังไม่มีรีวิว → "-"
    var ratingText: String {
        if let averageRating {
            return String(format: "%.1f", averageRating)
        }
        return "-"
    }
}
