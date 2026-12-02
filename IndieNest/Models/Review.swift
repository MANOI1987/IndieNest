//
//  Review.swift
//  IndieNest
//
//  รีวิว 1 รีวิว = 1 แถวในตาราง reviews
//  1 คนรีวิว 1 เกมได้ครั้งเดียว (แก้ไขได้)
//

import Foundation
import GRDB

nonisolated struct Review: Codable, Identifiable, Hashable, Sendable {
    var id: Int64?          // reviews.review_id
    var gameId: Int64
    var userId: Int64
    var rating: Int         // ดาว 1-5
    var comment: String?
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "review_id"
        case gameId = "game_id"
        case userId = "user_id"
        case rating, comment
        case createdAt = "created_at"
    }
}

nonisolated extension Review: FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "reviews"

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

/// รีวิว + ชื่อคนเขียน (ใช้แสดงในหน้า Game Details)
nonisolated struct ReviewWithAuthor: Identifiable, Hashable, Sendable, FetchableRecord {
    var review: Review
    var username: String

    var id: Int64 { review.id ?? 0 }

    init(row: Row) throws {
        review = try Review(row: row)
        username = row["username"]
    }
}
