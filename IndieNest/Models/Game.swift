//
//  Game.swift
//  IndieNest
//
//  เกม 1 เกม = 1 แถวในตาราง games
//

import Foundation
import GRDB

/// ประเภทเกม (ตรงกับค่าในคอลัมน์ games.genre)
nonisolated enum Genre: String, Codable, CaseIterable, Identifiable, DatabaseValueConvertible, Sendable {
    case horror = "Horror"
    case puzzle = "Puzzle"
    case adventure = "Adventure"
    case action = "Action"
    case other = "Other"

    var id: String { rawValue }
}

nonisolated struct Game: Codable, Identifiable, Hashable, Sendable {
    var id: Int64?          // games.game_id
    var userId: Int64       // games.user_id = ผู้พัฒนาที่โพสต์เกม
    var title: String
    var genre: Genre
    var coverURL: String?
    var itchURL: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "game_id"
        case userId = "user_id"
        case title, genre
        case coverURL = "cover_url"
        case itchURL = "itch_url"
        case createdAt = "created_at"
    }
}

nonisolated extension Game: FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "games"

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

/// เกม + ชื่อผู้พัฒนา + คะแนนเฉลี่ย + จำนวนรีวิว
/// ใช้แสดงใน GameCardView และหน้า Game Details
nonisolated struct GameSummary: Identifiable, Hashable, Sendable, FetchableRecord {
    var game: Game
    var developerName: String
    var averageRating: Double?   // nil = ยังไม่มีรีวิว
    var reviewCount: Int

    var id: Int64 { game.id ?? 0 }

    init(row: Row) throws {
        game = try Game(row: row)
        developerName = row["developer_name"]
        averageRating = row["avg_rating"]
        reviewCount = row["review_count"]
    }

    /// ข้อความคะแนน เช่น "4.5" หรือ "-" ถ้ายังไม่มีรีวิว
    var ratingText: String {
        guard let averageRating else { return "-" }
        return String(format: "%.1f", averageRating)
    }
}

/// ตัวเลือกการเรียงในหน้า Explore
nonisolated enum GameSort: String, CaseIterable, Identifiable, Sendable {
    case latest = "Latest"
    case highestRated = "Highest Rated"

    var id: String { rawValue }
}
