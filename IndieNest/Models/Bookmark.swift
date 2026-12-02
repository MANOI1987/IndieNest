//
//  Bookmark.swift
//  IndieNest
//
//  การบันทึกเกม 1 ครั้ง = 1 แถวในตาราง bookmarks
//

import Foundation
import GRDB

nonisolated struct Bookmark: Codable, Identifiable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "bookmarks"

    var id: Int64?          // bookmark_id
    var userId: Int64
    var gameId: Int64
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "bookmark_id"
        case userId = "user_id"
        case gameId = "game_id"
        case createdAt = "created_at"
    }

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
