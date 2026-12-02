//
//  User.swift
//  IndieNest
//
//  ผู้ใช้ 1 คน = 1 แถวในตาราง users
//

import Foundation
import GRDB

// nonisolated = ให้ใช้ struct นี้ได้จากทุก thread (GRDB อ่านฐานข้อมูลนอก main thread)
nonisolated struct User: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "users"   // ชื่อตารางใน SQLite

    var id: Int64?          // user_id (nil = ยังไม่ได้บันทึก)
    var username: String
    var email: String
    var password: String    // เก็บเป็น hash ไม่ใช่รหัสจริง
    var role: String        // "player" หรือ "developer"
    var createdAt: Date?

    // จับคู่ชื่อตัวแปรใน Swift กับชื่อคอลัมน์ในฐานข้อมูล
    enum CodingKeys: String, CodingKey {
        case id = "user_id"
        case username
        case email
        case password
        case role
        case createdAt = "created_at"
    }

    // บันทึกเสร็จแล้ว ให้เอา id ที่ฐานข้อมูลสร้างให้ ใส่กลับเข้ามา
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
