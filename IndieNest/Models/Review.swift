//
//  Review.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  แบบฟอร์มข้อมูล "รีวิว" มี 2 แบบ
//    1. Review           = รีวิว 1 แถวในตาราง reviews (ใช้ตอนเขียน/แก้รีวิว)
//    2. ReviewWithAuthor = รีวิว + ชื่อคนเขียน (ใช้โชว์ในหน้า Game Details)
//
//  กติกา: 1 คนรีวิวเกมเดียวกันได้ครั้งเดียว แต่กลับมาแก้ไขได้
//

import Foundation
import GRDB

// ======================================================================
// 1) Review: รีวิว 1 รีวิว (ตรงกับตาราง reviews)
// ======================================================================
nonisolated struct Review: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {

    // ข้อมูลนี้อยู่ในตาราง reviews
    static let databaseTableName = "reviews"

    var id: Int64?          // เลขประจำรีวิว (review_id)
    var gameId: Int64       // รีวิวเกมไหน (game_id)
    var userId: Int64       // ใครเขียน (user_id)
    var rating: Int         // ให้กี่ดาว (1-5)
    var comment: String?    // ข้อความรีวิว (? = ไม่เขียนก็ได้ ให้แค่ดาว)
    var createdAt: Date?    // วันเวลาที่เขียน

    // จับคู่ชื่อตัวแปร Swift ↔ ชื่อคอลัมน์ในฐานข้อมูล
    enum CodingKeys: String, CodingKey {
        case id = "review_id"
        case gameId = "game_id"
        case userId = "user_id"
        case rating
        case comment
        case createdAt = "created_at"
    }

    // บันทึกรีวิวใหม่เสร็จ → เอาเลข review_id ที่ฐานข้อมูลสร้างให้ ใส่กลับมา
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

// ======================================================================
// 2) ReviewWithAuthor: รีวิว + ชื่อคนเขียน
//    ได้จากการ JOIN ตาราง reviews กับ users ใน DatabaseManager.fetchReviews()
// ======================================================================
nonisolated struct ReviewWithAuthor: Codable, Identifiable, FetchableRecord {
    var id: Int64           // เลขประจำรีวิว
    var userId: Int64       // เลขคนเขียน (ใช้เช็กว่า "เป็นรีวิวของเราไหม" จะได้โชว์ปุ่มแก้ไข)
    var username: String    // ชื่อคนเขียน (มาจากตาราง users)
    var rating: Int         // ดาว 1-5
    var comment: String?    // ข้อความรีวิว
    var createdAt: Date     // วันเวลาที่เขียน

    enum CodingKeys: String, CodingKey {
        case id = "review_id"
        case userId = "user_id"
        case username
        case rating
        case comment
        case createdAt = "created_at"
    }
}
