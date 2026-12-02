//
//  DatabaseManager.swift
//  IndieNest
//
//  ไฟล์นี้เป็นตัวกลางระหว่าง "หน้าจอ" กับ "ฐานข้อมูล SQLite"
//  หน้าจอไม่ต้องเขียน SQL เอง แค่เรียกฟังก์ชันในนี้
//
//  วิธีใช้:  let games = try DatabaseManager.shared.fetchLatestGames()
//
//  เจ้าของไฟล์: Chakawee (ถ้าโดจิอยากได้ฟังก์ชันเพิ่ม บอกในกลุ่มหรือเปิด Issue)
//

import Foundation
import CryptoKit
import GRDB

// ข้อความ error ที่จะแสดงให้ผู้ใช้เห็น
nonisolated enum AppError: LocalizedError {
    case usernameTaken
    case emailTaken
    case invalidRating
    case emptyField

    var errorDescription: String? {
        switch self {
        case .usernameTaken: return "ชื่อผู้ใช้นี้มีคนใช้แล้ว"
        case .emailTaken:    return "อีเมลนี้มีคนใช้แล้ว"
        case .invalidRating: return "ให้ดาวได้ 1 ถึง 5 ดวงเท่านั้น"
        case .emptyField:    return "กรุณากรอกข้อมูลให้ครบ"
        }
    }
}

class DatabaseManager {

    // ทั้งแอปใช้ตัวนี้ตัวเดียว
    static let shared = DatabaseManager()

    // ตอนพัฒนาใช้ test.db (มีบัญชี player1-6, dev1-2 รหัส test1234)
    // ตอนส่งงานจริงเปลี่ยนเป็น "indienest.db"
    static let fileName = "test.db"

    var dbQueue: DatabaseQueue

    // เปิดฐานข้อมูลของแอป
    init() {
        do {
            let path = try DatabaseManager.copyDatabaseIfNeeded()
            dbQueue = try DatabaseQueue(path: path)
        } catch {
            fatalError("เปิดฐานข้อมูลไม่ได้: \(error)")
        }
    }

    // เปิดฐานข้อมูลจากไฟล์ที่ระบุ (ใช้ในเทส)
    init(path: String) throws {
        dbQueue = try DatabaseQueue(path: path)
    }

    // ไฟล์ .db ที่อยู่ในแอปแก้ไขไม่ได้
    // เลยต้องคัดลอกไปไว้ในโฟลเดอร์ของเครื่องก่อน (ทำแค่ครั้งแรก)
    static func copyDatabaseIfNeeded() throws -> String {
        let folder = try FileManager.default.url(for: .applicationSupportDirectory,
                                                 in: .userDomainMask,
                                                 appropriateFor: nil,
                                                 create: true)
        let target = folder.appendingPathComponent(fileName)

        if !FileManager.default.fileExists(atPath: target.path) {
            let source = Bundle.main.url(forResource: fileName, withExtension: nil)!
            try FileManager.default.copyItem(at: source, to: target)
        }
        return target.path
    }

    // แปลงรหัสผ่านเป็น hash ก่อนเก็บ (ไม่เก็บรหัสจริงในฐานข้อมูล)
    static func hashPassword(_ password: String) -> String {
        let digest = SHA256.hash(data: Data(password.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    // SQL ส่วนหัวที่ใช้ซ้ำ: ดึงเกม + ชื่อ developer + คะแนนเฉลี่ย + จำนวนรีวิว
    let gameSummarySQL = """
        SELECT g.*,
               u.username         AS developer_name,
               AVG(r.rating)      AS avg_rating,
               COUNT(r.review_id) AS review_count
        FROM games g
        JOIN users u ON u.user_id = g.user_id
        LEFT JOIN reviews r ON r.game_id = g.game_id
        """

    // =========================================================
    // MARK: - เกม (โดจิใช้)
    // =========================================================

    // Home Feed: เกมล่าสุดอยู่บนสุด
    func fetchLatestGames() throws -> [GameSummary] {
        let sql = gameSummarySQL + """
             GROUP BY g.game_id
             ORDER BY g.created_at DESC
            """
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: sql)
        }
    }

    // Explore: ค้นหาชื่อ + กรองประเภท + เรียงลำดับ
    // text = "" คือไม่ค้นหา, genre = nil คือทุกประเภท
    // sort = "Latest" หรือ "Highest Rated"
    func searchGames(text: String = "", genre: String? = nil, sort: String = "Latest") throws -> [GameSummary] {
        var sql = gameSummarySQL + " WHERE g.title LIKE ?"
        var arguments: [String] = ["%\(text)%"]

        if let genre {
            sql += " AND g.genre = ?"
            arguments.append(genre)
        }

        sql += " GROUP BY g.game_id"

        if sort == "Highest Rated" {
            sql += " ORDER BY avg_rating IS NULL, avg_rating DESC"   // เกมที่ยังไม่มีรีวิวไปอยู่ท้ายสุด
        } else {
            sql += " ORDER BY g.created_at DESC"
        }

        let finalSQL = sql
        let finalArguments = StatementArguments(arguments)
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: finalSQL, arguments: finalArguments)
        }
    }

    // Hidden Gems: รีวิวน้อย (1-5 รีวิว) แต่คะแนนเฉลี่ยดี (4.0 ขึ้นไป)
    func fetchHiddenGems() throws -> [GameSummary] {
        let sql = gameSummarySQL + """
             GROUP BY g.game_id
             HAVING COUNT(r.review_id) BETWEEN 1 AND 5
                AND AVG(r.rating) >= 4.0
             ORDER BY avg_rating DESC
            """
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: sql)
        }
    }

    // Game Details: ข้อมูลเกม 1 เกม (nil = ไม่เจอเกม)
    func fetchGame(id: Int64) throws -> GameSummary? {
        let sql = gameSummarySQL + " WHERE g.game_id = ? GROUP BY g.game_id"
        return try dbQueue.read { db in
            try GameSummary.fetchOne(db, sql: sql, arguments: [id])
        }
    }

    // =========================================================
    // MARK: - รีวิว (โดจิใช้)
    // =========================================================

    // รีวิวทั้งหมดของเกม + ชื่อคนเขียน (ใหม่สุดอยู่บน)
    func fetchReviews(gameId: Int64) throws -> [ReviewWithAuthor] {
        let sql = """
            SELECT r.*, u.username
            FROM reviews r
            JOIN users u ON u.user_id = r.user_id
            WHERE r.game_id = ?
            ORDER BY r.created_at DESC
            """
        return try dbQueue.read { db in
            try ReviewWithAuthor.fetchAll(db, sql: sql, arguments: [gameId])
        }
    }

    // รีวิวของเราในเกมนี้ (nil = ยังไม่เคยรีวิว) ใช้เติมฟอร์มตอนแก้รีวิว
    func fetchMyReview(gameId: Int64, userId: Int64) throws -> Review? {
        try dbQueue.read { db in
            try Review.fetchOne(db, sql: "SELECT * FROM reviews WHERE game_id = ? AND user_id = ?",
                                arguments: [gameId, userId])
        }
    }

    // เขียนรีวิว: ถ้าเคยรีวิวแล้วจะแก้ของเดิม ถ้ายังไม่เคยจะเพิ่มใหม่
    func saveReview(gameId: Int64, userId: Int64, rating: Int, comment: String?) throws {
        if rating < 1 || rating > 5 {
            throw AppError.invalidRating
        }
        try dbQueue.write { db in
            var review = try Review.fetchOne(db, sql: "SELECT * FROM reviews WHERE game_id = ? AND user_id = ?",
                                             arguments: [gameId, userId])
            if review != nil {
                // เคยรีวิวแล้ว → แก้ไข
                review!.rating = rating
                review!.comment = comment
                try review!.update(db)
            } else {
                // ยังไม่เคยรีวิว → เพิ่มใหม่
                var newReview = Review(gameId: gameId, userId: userId,
                                       rating: rating, comment: comment, createdAt: Date())
                try newReview.insert(db)
            }
        }
    }

    // =========================================================
    // MARK: - Bookmark
    // =========================================================

    // เกมนี้ถูกบันทึกไว้หรือยัง
    func isBookmarked(userId: Int64, gameId: Int64) throws -> Bool {
        try dbQueue.read { db in
            let count = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM bookmarks WHERE user_id = ? AND game_id = ?",
                                         arguments: [userId, gameId]) ?? 0
            return count > 0
        }
    }

    // กดครั้งแรก = บันทึก, กดอีกครั้ง = ยกเลิก
    // คืนค่า true ถ้าตอนนี้บันทึกอยู่
    func toggleBookmark(userId: Int64, gameId: Int64) throws -> Bool {
        if try isBookmarked(userId: userId, gameId: gameId) {
            try dbQueue.write { db in
                try db.execute(sql: "DELETE FROM bookmarks WHERE user_id = ? AND game_id = ?",
                               arguments: [userId, gameId])
            }
            return false
        } else {
            try dbQueue.write { db in
                var bookmark = Bookmark(userId: userId, gameId: gameId, createdAt: Date())
                try bookmark.insert(db)
            }
            return true
        }
    }

    // หน้า Bookmarks: เกมที่ผู้ใช้บันทึกไว้ (บันทึกล่าสุดอยู่บน)
    func fetchBookmarkedGames(userId: Int64) throws -> [GameSummary] {
        let sql = gameSummarySQL + """
             JOIN bookmarks b ON b.game_id = g.game_id
             WHERE b.user_id = ?
             GROUP BY g.game_id
             ORDER BY b.created_at DESC
            """
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: sql, arguments: [userId])
        }
    }

    // =========================================================
    // MARK: - ผู้ใช้ (Chakawee ใช้)
    // =========================================================

    // Login ด้วย username หรือ email (nil = ชื่อหรือรหัสผ่านผิด)
    func login(usernameOrEmail: String, password: String) throws -> User? {
        let name = usernameOrEmail.lowercased()
        let hash = DatabaseManager.hashPassword(password)
        return try dbQueue.read { db in
            try User.fetchOne(db, sql: """
                SELECT * FROM users
                WHERE (LOWER(username) = ? OR email = ?) AND password = ?
                """, arguments: [name, name, hash])
        }
    }

    // สมัครสมาชิก (role = "player" หรือ "developer")
    func register(username: String, email: String, password: String, role: String) throws -> User {
        if username.isEmpty || email.isEmpty || password.isEmpty {
            throw AppError.emptyField
        }
        let mail = email.lowercased()
        let hash = DatabaseManager.hashPassword(password)

        return try dbQueue.write { db in
            // เช็กชื่อซ้ำ
            let sameName = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM users WHERE LOWER(username) = ?",
                                            arguments: [username.lowercased()]) ?? 0
            if sameName > 0 { throw AppError.usernameTaken }

            // เช็กอีเมลซ้ำ
            let sameEmail = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM users WHERE email = ?",
                                             arguments: [mail]) ?? 0
            if sameEmail > 0 { throw AppError.emailTaken }

            var user = User(username: username, email: mail,
                            password: hash,
                            role: role, createdAt: Date())
            try user.insert(db)
            return user
        }
    }

    // ดึงข้อมูลผู้ใช้จาก id
    func fetchUser(id: Int64) throws -> User? {
        try dbQueue.read { db in
            try User.fetchOne(db, key: id)
        }
    }

    // =========================================================
    // MARK: - เกมของ Developer (Chakawee ใช้)
    // =========================================================

    // My Games: เกมที่ developer คนนี้โพสต์
    func fetchGames(developerId: Int64) throws -> [GameSummary] {
        let sql = gameSummarySQL + """
             WHERE g.user_id = ?
             GROUP BY g.game_id
             ORDER BY g.created_at DESC
            """
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: sql, arguments: [developerId])
        }
    }

    // Create Game Form
    func createGame(developerId: Int64, title: String, genre: String,
                    coverURL: String?, itchURL: String) throws -> Game {
        if title.isEmpty || itchURL.isEmpty {
            throw AppError.emptyField
        }
        return try dbQueue.write { db in
            var game = Game(userId: developerId, title: title, genre: genre,
                            coverURL: coverURL, itchURL: itchURL, createdAt: Date())
            try game.insert(db)
            return game
        }
    }

    // Delete Game (รีวิวและบุ๊กมาร์กของเกมนี้จะถูกลบตามไปเอง เพราะตั้ง ON DELETE CASCADE ไว้)
    func deleteGame(id: Int64) throws {
        try dbQueue.write { db in
            _ = try Game.deleteOne(db, key: id)
        }
    }
}
