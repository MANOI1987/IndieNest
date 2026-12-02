//
//  DatabaseManager.swift
//  IndieNest
//
//  จุดเดียวที่แอปคุยกับฐานข้อมูล SQLite (ผ่าน GRDB)
//  เจ้าของไฟล์: Chakawee — ถ้าต้องการฟังก์ชันเพิ่ม ให้เปิด Issue หรือบอกในกลุ่ม
//
//  วิธีใช้ในหน้าจอ:
//      let games = try DatabaseManager.shared.fetchLatestGames()
//

import Foundation
import CryptoKit
import GRDB

/// ข้อผิดพลาดที่หน้าจอควรแสดงให้ผู้ใช้เห็น
nonisolated enum AppError: LocalizedError, Equatable {
    case usernameTaken
    case emailTaken
    case invalidRating
    case emptyField(String)

    var errorDescription: String? {
        switch self {
        case .usernameTaken: return "ชื่อผู้ใช้นี้มีคนใช้แล้ว"
        case .emailTaken: return "อีเมลนี้มีคนใช้แล้ว"
        case .invalidRating: return "ให้ดาวได้ 1 ถึง 5 ดวงเท่านั้น"
        case .emptyField(let name): return "กรุณากรอก\(name)"
        }
    }
}

nonisolated final class DatabaseManager: Sendable {

    /// ตัวที่ทั้งแอปใช้ร่วมกัน
    /// - Debug (กด Run ใน Xcode) ใช้ test.db  → มีบัญชีทดสอบ player1-6, dev1-2 (รหัส test1234)
    /// - Release ใช้ indienest.db
    static let shared: DatabaseManager = {
        do {
            return try DatabaseManager(bundledFileName: bundledFileName)
        } catch {
            fatalError("เปิดฐานข้อมูลไม่ได้: \(error)")
        }
    }()

    #if DEBUG
    static let bundledFileName = "test.db"
    #else
    static let bundledFileName = "indienest.db"
    #endif

    let dbQueue: DatabaseQueue

    /// เปิดฐานข้อมูลจากไฟล์ที่ระบุ (ใช้ในการทดสอบ)
    init(path: String) throws {
        dbQueue = try DatabaseQueue(path: path)
    }

    /// คัดลอกไฟล์ .db ที่ฝังมากับแอปไปไว้ใน Application Support ครั้งแรก
    /// (ไฟล์ในแอปแก้ไขไม่ได้ ต้องคัดลอกออกมาก่อนถึงจะเขียนข้อมูลได้)
    convenience init(bundledFileName: String) throws {
        let url = try Self.writableURL(for: bundledFileName)
        try self.init(path: url.path)
    }

    static func writableURL(for fileName: String) throws -> URL {
        let folder = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask,
            appropriateFor: nil, create: true)
        let url = folder.appendingPathComponent(fileName)
        if !FileManager.default.fileExists(atPath: url.path) {
            let name = (fileName as NSString).deletingPathExtension
            let ext = (fileName as NSString).pathExtension
            guard let bundled = Bundle.main.url(forResource: name, withExtension: ext) else {
                throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: fileName])
            }
            try FileManager.default.copyItem(at: bundled, to: url)
        }
        return url
    }

    // MARK: - SQL ที่ใช้ซ้ำ

    /// เกม + ชื่อผู้พัฒนา + คะแนนเฉลี่ย + จำนวนรีวิว (ต่อด้วย WHERE / GROUP BY เอง)
    private static let summarySelect = """
        SELECT g.*,
               u.username         AS developer_name,
               AVG(r.rating)      AS avg_rating,
               COUNT(r.review_id) AS review_count
        FROM games g
        JOIN users u ON u.user_id = g.user_id
        LEFT JOIN reviews r ON r.game_id = g.game_id
        """

    static func hashPassword(_ password: String) -> String {
        SHA256.hash(data: Data(password.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }

    // MARK: - เกม (โดจิใช้)

    /// Home Feed: เกมล่าสุดก่อน
    func fetchLatestGames() throws -> [GameSummary] {
        try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: """
                \(Self.summarySelect)
                GROUP BY g.game_id
                ORDER BY g.created_at DESC, g.game_id DESC
                """)
        }
    }

    /// Explore: ค้นหาชื่อ + กรองประเภท + เรียงลำดับ
    /// - text: ว่างได้ (= ไม่ค้นหา)   - genre: nil = ทุกประเภท
    func searchGames(text: String = "", genre: Genre? = nil, sort: GameSort = .latest) throws -> [GameSummary] {
        let order: String
        switch sort {
        case .latest:
            order = "g.created_at DESC, g.game_id DESC"
        case .highestRated:
            order = "avg_rating IS NULL, avg_rating DESC, review_count DESC"
        }
        let pattern = "%\(text.trimmingCharacters(in: .whitespaces))%"
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: """
                \(Self.summarySelect)
                WHERE g.title LIKE ?
                  AND (? IS NULL OR g.genre = ?)
                GROUP BY g.game_id
                ORDER BY \(order)
                """, arguments: [pattern, genre, genre])
        }
    }

    /// Hidden Gems: เกมที่มีรีวิว 1-5 รีวิว และคะแนนเฉลี่ยตั้งแต่ 4.0 ขึ้นไป
    func fetchHiddenGems() throws -> [GameSummary] {
        try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: """
                \(Self.summarySelect)
                GROUP BY g.game_id
                HAVING COUNT(r.review_id) BETWEEN 1 AND 5
                   AND AVG(r.rating) >= 4.0
                ORDER BY avg_rating DESC, review_count DESC
                """)
        }
    }

    /// Game Details: ข้อมูลเกม 1 เกม
    func fetchGame(id: Int64) throws -> GameSummary? {
        try dbQueue.read { db in
            try GameSummary.fetchOne(db, sql: """
                \(Self.summarySelect)
                WHERE g.game_id = ?
                GROUP BY g.game_id
                """, arguments: [id])
        }
    }

    // MARK: - รีวิว (โดจิใช้)

    /// รีวิวทั้งหมดของเกม ใหม่สุดก่อน
    func fetchReviews(gameId: Int64) throws -> [ReviewWithAuthor] {
        try dbQueue.read { db in
            try ReviewWithAuthor.fetchAll(db, sql: """
                SELECT r.*, u.username
                FROM reviews r
                JOIN users u ON u.user_id = r.user_id
                WHERE r.game_id = ?
                ORDER BY r.created_at DESC, r.review_id DESC
                """, arguments: [gameId])
        }
    }

    /// รีวิวของผู้ใช้คนนี้ในเกมนี้ (nil = ยังไม่เคยรีวิว) ใช้เติมฟอร์มตอนแก้รีวิว
    func fetchMyReview(gameId: Int64, userId: Int64) throws -> Review? {
        try dbQueue.read { db in
            try Review
                .filter(Column("game_id") == gameId && Column("user_id") == userId)
                .fetchOne(db)
        }
    }

    /// เขียนรีวิวใหม่ หรือแก้รีวิวเดิมของตัวเอง (1 คนรีวิว 1 เกมได้ครั้งเดียว)
    @discardableResult
    func saveReview(gameId: Int64, userId: Int64, rating: Int, comment: String?) throws -> Review {
        guard (1...5).contains(rating) else { throw AppError.invalidRating }
        let text = comment?.trimmingCharacters(in: .whitespacesAndNewlines)
        return try dbQueue.write { db in
            if var review = try Review
                .filter(Column("game_id") == gameId && Column("user_id") == userId)
                .fetchOne(db) {
                review.rating = rating
                review.comment = text
                try review.update(db)
                return review
            }
            var review = Review(id: nil, gameId: gameId, userId: userId,
                                rating: rating, comment: text, createdAt: Date())
            try review.insert(db)
            return review
        }
    }

    // MARK: - Bookmark (โดจิใช้ปุ่ม, Chakawee ใช้หน้ารายการ)

    func isBookmarked(userId: Int64, gameId: Int64) throws -> Bool {
        try dbQueue.read { db in
            try Bookmark
                .filter(Column("user_id") == userId && Column("game_id") == gameId)
                .fetchCount(db) > 0
        }
    }

    /// กดครั้งแรก = บันทึก, กดอีกครั้ง = เอาออก
    /// - Returns: true ถ้าตอนนี้บันทึกอยู่
    @discardableResult
    func toggleBookmark(userId: Int64, gameId: Int64) throws -> Bool {
        try dbQueue.write { db in
            let existing = Bookmark.filter(Column("user_id") == userId && Column("game_id") == gameId)
            if try existing.fetchCount(db) > 0 {
                try existing.deleteAll(db)
                return false
            }
            var bookmark = Bookmark(id: nil, userId: userId, gameId: gameId, createdAt: Date())
            try bookmark.insert(db)
            return true
        }
    }

    /// หน้า Bookmarks: เกมที่ผู้ใช้บันทึกไว้ บันทึกล่าสุดก่อน
    func fetchBookmarkedGames(userId: Int64) throws -> [GameSummary] {
        try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: """
                SELECT g.*,
                       u.username         AS developer_name,
                       AVG(r.rating)      AS avg_rating,
                       COUNT(r.review_id) AS review_count
                FROM bookmarks b
                JOIN games g ON g.game_id = b.game_id
                JOIN users u ON u.user_id = g.user_id
                LEFT JOIN reviews r ON r.game_id = g.game_id
                WHERE b.user_id = ?
                GROUP BY g.game_id
                ORDER BY MAX(b.created_at) DESC
                """, arguments: [userId])
        }
    }

    // MARK: - ผู้ใช้ (Chakawee ใช้)

    /// เข้าสู่ระบบด้วย username หรือ email
    /// - Returns: nil ถ้าชื่อหรือรหัสผ่านไม่ถูก
    func login(usernameOrEmail: String, password: String) throws -> User? {
        let name = usernameOrEmail.trimmingCharacters(in: .whitespaces)
        let hash = Self.hashPassword(password)
        return try dbQueue.read { db in
            try User
                .filter(Column("username") == name || Column("email") == name.lowercased())
                .filter(Column("password") == hash)
                .fetchOne(db)
        }
    }

    /// สมัครสมาชิก
    func register(username: String, email: String, password: String, role: UserRole) throws -> User {
        let name = username.trimmingCharacters(in: .whitespaces)
        let mail = email.trimmingCharacters(in: .whitespaces).lowercased()
        guard !name.isEmpty else { throw AppError.emptyField("ชื่อผู้ใช้") }
        guard !mail.isEmpty else { throw AppError.emptyField("อีเมล") }
        guard !password.isEmpty else { throw AppError.emptyField("รหัสผ่าน") }

        return try dbQueue.write { db in
            if try User.filter(Column("username") == name).fetchCount(db) > 0 {
                throw AppError.usernameTaken
            }
            if try User.filter(Column("email") == mail).fetchCount(db) > 0 {
                throw AppError.emailTaken
            }
            var user = User(id: nil, username: name, email: mail,
                            password: Self.hashPassword(password), role: role,
                            createdAt: Date())
            try user.insert(db)
            return user
        }
    }

    func fetchUser(id: Int64) throws -> User? {
        try dbQueue.read { db in try User.fetchOne(db, key: id) }
    }

    // MARK: - เกมของผู้พัฒนา (Chakawee ใช้)

    /// My Games: เกมที่ developer คนนี้โพสต์
    func fetchGames(developerId: Int64) throws -> [GameSummary] {
        try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: """
                \(Self.summarySelect)
                WHERE g.user_id = ?
                GROUP BY g.game_id
                ORDER BY g.created_at DESC, g.game_id DESC
                """, arguments: [developerId])
        }
    }

    /// Create Game Form
    @discardableResult
    func createGame(developerId: Int64, title: String, genre: Genre,
                    coverURL: String?, itchURL: String) throws -> Game {
        let name = title.trimmingCharacters(in: .whitespaces)
        let link = itchURL.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { throw AppError.emptyField("ชื่อเกม") }
        guard !link.isEmpty else { throw AppError.emptyField("ลิงก์ itch.io") }
        let cover = coverURL?.trimmingCharacters(in: .whitespaces)

        return try dbQueue.write { db in
            var game = Game(id: nil, userId: developerId, title: name, genre: genre,
                            coverURL: (cover?.isEmpty ?? true) ? nil : cover,
                            itchURL: link, createdAt: Date())
            try game.insert(db)
            return game
        }
    }

    /// Delete Game (รีวิวและบุ๊กมาร์กของเกมนี้จะถูกลบตามอัตโนมัติ)
    func deleteGame(id: Int64) throws {
        _ = try dbQueue.write { db in
            try Game.deleteOne(db, key: id)
        }
    }
}
