//
//  Bookmark.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  แบบฟอร์มข้อมูล "การบันทึกเกม (Bookmark)" 1 ครั้ง = 1 แถวในตาราง bookmarks
//  เช่น "player1 กดบันทึก Horror Game ไว้" = 1 แถว
//
//  ตารางนี้เป็นตัวเชื่อม users กับ games แบบ M:N
//  (1 คนบันทึกได้หลายเกม และ 1 เกมถูกบันทึกได้โดยหลายคน)
//

import Foundation
import GRDB

nonisolated struct Bookmark: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {

    // ข้อมูลนี้อยู่ในตาราง bookmarks
    static let databaseTableName = "bookmarks"

    var id: Int64?          // เลขประจำบุ๊กมาร์ก (bookmark_id)
    var userId: Int64       // ใครเป็นคนบันทึก
    var gameId: Int64       // บันทึกเกมไหน
    var createdAt: Date?    // บันทึกเมื่อไหร่ (ใช้เรียงอันล่าสุดขึ้นก่อน)

    // จับคู่ชื่อตัวแปร Swift ↔ ชื่อคอลัมน์ในฐานข้อมูล
    enum CodingKeys: String, CodingKey {
        case id = "bookmark_id"
        case userId = "user_id"
        case gameId = "game_id"
        case createdAt = "created_at"
    }

    // บันทึกเสร็จ → เอาเลข bookmark_id ที่ฐานข้อมูลสร้างให้ ใส่กลับมา
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
