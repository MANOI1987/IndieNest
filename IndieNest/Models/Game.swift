//
//  Game.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  แบบฟอร์มข้อมูล "เกม" มี 2 แบบ
//    1. Game        = ข้อมูลเกม 1 แถวในตาราง games (ใช้ตอนบันทึก/ลบเกม)
//    2. GameSummary = ข้อมูลเกมพร้อมโชว์บนหน้าจอ (มีชื่อคนทำ + คะแนนเฉลี่ย + จำนวนรีวิว เพิ่มมา)
//

import Foundation
import GRDB

// ======================================================================
// 0) GameGenre: หมวดหมู่มาตรฐานของ itch.io (เรียงตามนี้ในตัวเลือกบนหน้าจอ)
// ======================================================================
nonisolated enum GameGenre: String, CaseIterable, Codable {
    case action = "Action"
    case adventure = "Adventure"
    case cardGame = "Card Game"
    case educational = "Educational"
    case fighting = "Fighting"
    case interactiveFiction = "Interactive Fiction"
    case platformer = "Platformer"
    case puzzle = "Puzzle"
    case racing = "Racing"
    case rhythm = "Rhythm"
    case rolePlaying = "Role Playing"
    case shooter = "Shooter"
    case simulation = "Simulation"
    case sports = "Sports"
    case strategy = "Strategy"
    case survival = "Survival"
    case visualNovel = "Visual Novel"
    case other = "Other"
}

// ======================================================================
// 1) Game: ข้อมูลเกม 1 เกม (ตรงกับตาราง games)
// ======================================================================
nonisolated struct Game: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {

    // ข้อมูลนี้อยู่ในตาราง games
    static let databaseTableName = "games"

    // ---------- ข้อมูลแต่ละช่อง ----------
    var id: Int64?          // เลขประจำเกม (game_id)
    var userId: Int64       // เลข user_id ของ developer ที่โพสต์เกมนี้
    var title: String       // ชื่อเกม
    var genre: String       // ประเภทเกม เช่น "Horror"
    var coverURL: String?   // ลิงก์รูปปก (? = ไม่ใส่ก็ได้)
    var itchURL: String     // ลิงก์ไปหน้าเกมบน itch.io
    var createdAt: Date?    // วันเวลาที่โพสต์ (ใช้เรียงเกมใหม่ล่าสุด)
    var trailerURL: String? = nil   // ลิงก์ตัวอย่างเกม YouTube (ไม่ใส่ก็ได้)

    // จับคู่ชื่อตัวแปร Swift ↔ ชื่อคอลัมน์ในฐานข้อมูล
    enum CodingKeys: String, CodingKey {
        case id = "game_id"
        case userId = "user_id"
        case title
        case genre
        case coverURL = "cover_url"
        case itchURL = "itch_url"
        case createdAt = "created_at"
        case trailerURL = "trailer_url"
    }

    // บันทึกเกมใหม่เสร็จ → เอาเลข game_id ที่ฐานข้อมูลสร้างให้ ใส่กลับมา
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

// ======================================================================
// 2) GameSummary: ข้อมูลเกมสำหรับ "แสดงบนหน้าจอ"
//    = ข้อมูลเกม + ชื่อ developer + คะแนนเฉลี่ย + จำนวนรีวิว
//    ได้มาจากการ JOIN หลายตาราง (games + users + reviews) ใน DatabaseManager
//    ใช้ใน: การ์ดเกม, Home Feed, Explore, Hidden Gems, Game Details
// ======================================================================
nonisolated struct GameSummary: Codable, Identifiable, FetchableRecord {
    // (ไม่มี MutablePersistableRecord เพราะใช้ "อ่าน" อย่างเดียว ไม่ได้บันทึก)

    var id: Int64               // เลขประจำเกม
    var userId: Int64           // เลข developer
    var title: String           // ชื่อเกม
    var genre: String           // ประเภทเกม
    var coverURL: String?       // ลิงก์รูปปก
    var itchURL: String         // ลิงก์ itch.io
    var developerName: String   // ชื่อ developer (ดึงมาจากตาราง users)
    var averageRating: Double?  // คะแนนเฉลี่ย เช่น 4.5 (nil = ยังไม่มีใครรีวิว)
    var reviewCount: Int        // จำนวนรีวิวทั้งหมด
    var trailerURL: String? = nil   // ลิงก์ตัวอย่างเกม YouTube (nil = ไม่มี)

    // จับคู่ชื่อ: ฝั่งขวาคือชื่อคอลัมน์ที่ได้จาก SQL ใน DatabaseManager
    enum CodingKeys: String, CodingKey {
        case id = "game_id"
        case userId = "user_id"
        case title
        case genre
        case coverURL = "cover_url"
        case itchURL = "itch_url"
        case developerName = "developer_name"   // มาจาก  u.username AS developer_name
        case averageRating = "avg_rating"       // มาจาก  AVG(r.rating) AS avg_rating
        case reviewCount = "review_count"       // มาจาก  COUNT(r.review_id) AS review_count
        case trailerURL = "trailer_url"
    }

    // คะแนนแบบข้อความ พร้อมเอาไปโชว์บนหน้าจอเลย
    // เช่น 4.5 → "4.5", ถ้ายังไม่มีรีวิว → "-"
    var ratingText: String {
        if let averageRating {                          // ถ้ามีคะแนน
            return String(format: "%.1f", averageRating) // แสดงทศนิยม 1 ตำแหน่ง
        }
        return "-"                                       // ไม่มีคะแนน
    }
}
