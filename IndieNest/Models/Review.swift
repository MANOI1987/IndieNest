//
//  Review.swift
//  IndieNest
//
//  รีวิว 1 รีวิว = 1 แถวในตาราง reviews
//  1 คนรีวิว 1 เกมได้ครั้งเดียว (แก้ไขได้)
//

import Foundation
import GRDB

nonisolated struct Review: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "reviews"

    var id: Int64?          // review_id
    var gameId: Int64
    var userId: Int64
    var rating: Int         // ดาว 1-5
    var comment: String?
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "review_id"
        case gameId = "game_id"
        case userId = "user_id"
        case rating
        case comment
        case createdAt = "created_at"
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

// รีวิว + ชื่อคนเขียน สำหรับแสดงในหน้า Game Details
nonisolated struct ReviewWithAuthor: Codable, Identifiable, FetchableRecord {
    var id: Int64
    var userId: Int64
    var username: String
    var rating: Int
    var comment: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id = "review_id"
        case userId = "user_id"
        case username
        case rating
        case comment
        case createdAt = "created_at"
    }
}
