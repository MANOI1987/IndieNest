//
//  Game.swift
//  IndieNest
//
//  เกม 1 เกม = 1 แถวในตาราง games
//

import Foundation
import GRDB

nonisolated struct Game: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "games"

    // ประเภทเกมที่เลือกได้ (ต้องตรงกับ CHECK ใน schema.sql)
    static let genres = ["Horror", "Puzzle", "Adventure", "Action", "Other"]

    var id: Int64?          // game_id
    var userId: Int64       // user_id ของ developer ที่โพสต์
    var title: String
    var genre: String
    var coverURL: String?
    var itchURL: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "game_id"
        case userId = "user_id"
        case title
        case genre
        case coverURL = "cover_url"
        case itchURL = "itch_url"
        case createdAt = "created_at"
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

// ข้อมูลเกมสำหรับแสดงบนหน้าจอ (GameCardView / Game Details)
// = ข้อมูลเกม + ชื่อ developer + คะแนนเฉลี่ย + จำนวนรีวิว
nonisolated struct GameSummary: Codable, Identifiable, FetchableRecord {
    var id: Int64
    var userId: Int64
    var title: String
    var genre: String
    var coverURL: String?
    var itchURL: String
    var developerName: String
    var averageRating: Double?   // nil = ยังไม่มีรีวิว
    var reviewCount: Int

    enum CodingKeys: String, CodingKey {
        case id = "game_id"
        case userId = "user_id"
        case title
        case genre
        case coverURL = "cover_url"
        case itchURL = "itch_url"
        case developerName = "developer_name"
        case averageRating = "avg_rating"
        case reviewCount = "review_count"
    }

    // คะแนนแบบข้อความ เช่น "4.5" หรือ "-" ถ้ายังไม่มีรีวิว
    var ratingText: String {
        if let averageRating {
            return String(format: "%.1f", averageRating)
        }
        return "-"
    }
}
