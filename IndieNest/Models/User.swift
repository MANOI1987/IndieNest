//
//  User.swift
//  IndieNest
//
//  ผู้ใช้ 1 คน = 1 แถวในตาราง users
//

import Foundation
import GRDB

/// บทบาทของผู้ใช้ (ตรงกับค่าในคอลัมน์ users.role)
nonisolated enum UserRole: String, Codable, CaseIterable, DatabaseValueConvertible, Sendable {
    case player
    case developer
}

nonisolated struct User: Codable, Identifiable, Hashable, Sendable {
    var id: Int64?          // users.user_id (nil = ยังไม่ได้บันทึก)
    var username: String
    var email: String
    var password: String    // เก็บเป็น SHA-256 hash เสมอ
    var role: UserRole
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "user_id"
        case username, email, password, role
        case createdAt = "created_at"
    }

    var isDeveloper: Bool { role == .developer }
}

nonisolated extension User: FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "users"

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
