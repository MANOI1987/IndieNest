//
//  DatabaseManager.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  "พนักงานคลังข้อมูล" ของแอป เป็นคนเดียวที่เข้าไปอ่าน/เขียนฐานข้อมูล SQLite ได้
//  หน้าจอทุกหน้าไม่ต้องเขียน SQL เอง แค่เรียกฟังก์ชันในไฟล์นี้
//
//  ภาพรวม:   หน้าจอ  →  DatabaseManager  →  test.db (SQLite)
//
//  วิธีเรียกใช้:   let games = try DatabaseManager.shared.fetchLatestGames()
//
//  เจ้าของไฟล์: Chakawee (ถ้าโดจิอยากได้ฟังก์ชันเพิ่ม บอกในกลุ่มหรือเปิด Issue)
//

import Foundation   // ชุดคำสั่งพื้นฐาน (FileManager, Date, Bundle ฯลฯ)
import CryptoKit    // ชุดคำสั่งเข้ารหัสของ Apple (ใช้ทำ SHA-256 hash รหัสผ่าน)
import GRDB         // ไลบรารีคุยกับ SQLite

// ======================================================================
// AppError: ข้อความ error ที่จะโชว์ให้ผู้ใช้เห็น (ภาษาไทย)
// ======================================================================
// enum = รายการตัวเลือกที่เป็นไปได้
// LocalizedError = ทำให้ error.localizedDescription ได้ข้อความที่เราเขียนเอง
nonisolated enum AppError: LocalizedError {
    case usernameTaken      // ชื่อผู้ใช้ซ้ำ
    case emailTaken         // อีเมลซ้ำ
    case invalidRating      // ให้ดาวไม่อยู่ใน 1-5
    case emptyField         // กรอกข้อมูลไม่ครบ
    case notDeveloper       // Player พยายามโพสต์เกม
    case notOwner           // พยายามแก้ไข/ลบเกมของคนอื่น
    case databaseMissing    // หาไฟล์ฐานข้อมูลในแอปไม่เจอ

    // ข้อความของแต่ละ error
    var errorDescription: String? {
        switch self {       // ดูว่าเป็น error แบบไหน แล้วคืนข้อความที่ตรงกัน
        case .usernameTaken: return "ชื่อผู้ใช้นี้มีคนใช้แล้ว"
        case .emailTaken:    return "อีเมลนี้มีคนใช้แล้ว"
        case .invalidRating: return "ให้ดาวได้ 1 ถึง 5 ดวงเท่านั้น"
        case .emptyField:    return "กรุณากรอกข้อมูลให้ครบ"
        case .notDeveloper:  return "เฉพาะ Developer เท่านั้นที่โพสต์เกมได้"
        case .notOwner:      return "แก้ไขหรือลบได้เฉพาะเกมของตัวเอง"
        case .databaseMissing: return "ไม่พบไฟล์ฐานข้อมูลในแอป"
        }
    }
}

// ======================================================================
// DatabaseManager
// ======================================================================
class DatabaseManager {

    // shared = ตัวที่ทั้งแอปใช้ร่วมกัน (มีแค่ตัวเดียว เรียกจากที่ไหนก็ได้ตัวเดียวกัน)
    static let shared = DatabaseManager()

    // ชื่อไฟล์ฐานข้อมูลที่ใช้
    // ตอนพัฒนาใช้ test.db (มีบัญชี player1-6, dev1-2 รหัส test1234)
    // ตอนส่งงานจริงเปลี่ยนเป็น "indienest.db"
    static let fileName = "test.db"

    // dbQueue = "ประตู" เข้าฐานข้อมูล ทุกครั้งที่อ่าน/เขียนต้องผ่านตัวนี้
    // (คิว = ทำทีละคำสั่ง ข้อมูลจะไม่ตีกัน)
    var dbQueue: DatabaseQueue

    // ------------------------------------------------------------------
    // init = ทำงานตอนสร้าง DatabaseManager (ตอนเปิดแอป)
    // ------------------------------------------------------------------

    // เปิดฐานข้อมูลของแอป
    init() {
        do {
            let path = try DatabaseManager.copyDatabaseIfNeeded()  // หาที่อยู่ไฟล์ .db (คัดลอกถ้ายังไม่มี)
            dbQueue = try DatabaseQueue(path: path)                // เปิดฐานข้อมูลจากไฟล์นั้น
            try DatabaseManager.migrate(dbQueue)                   // อัปเดตโครงสร้างตารางให้ทันสมัย
        } catch {
            // เปิดไม่ได้ = แอปทำงานต่อไม่ได้ → หยุดแอปพร้อมบอกสาเหตุ
            fatalError("เปิดฐานข้อมูลไม่ได้: \(error)")
        }
    }

    // เปิดฐานข้อมูลจากไฟล์ที่ระบุเอง (ใช้ในเทส จะได้ทดสอบกับไฟล์สำเนา ไม่แตะข้อมูลจริง)
    init(path: String) throws {
        dbQueue = try DatabaseQueue(path: path)
        try DatabaseManager.migrate(dbQueue)
    }

    // Migration: เพิ่มคอลัมน์ใหม่ให้ฐานข้อมูลเดิมที่มีอยู่แล้วในเครื่อง โดยข้อมูลเดิมไม่หาย
    // เช็กก่อนว่ามีคอลัมน์หรือยัง → รันกี่ครั้งก็ปลอดภัย (เปิดแอปครั้งต่อไปจะไม่เพิ่มซ้ำ)
    static func migrate(_ dbQueue: DatabaseQueue) throws {
        try dbQueue.write { db in
            let columns = try db.columns(in: "games").map { $0.name }
            if !columns.contains("trailer_url") {
                try db.execute(sql: "ALTER TABLE games ADD COLUMN trailer_url TEXT")   // ลิงก์ตัวอย่างเกม (ว่างได้)
            }
        }
        try removeGenreCheck(dbQueue)
    }

    // ฐานข้อมูลเดิมมี CHECK ที่รับ genre แค่ 5 ค่า → สร้างตาราง games ใหม่โดยไม่มี CHECK
    // SQLite ลบ CHECK ตรงๆ ไม่ได้ จึงต้องสร้างตารางใหม่ → คัดลอกข้อมูล → ลบตารางเก่า → เปลี่ยนชื่อ
    // DatabaseMigrator ปิด foreign key ให้ระหว่างทำ รีวิวและบุ๊กมาร์กจึงไม่ถูกลบตาม (ON DELETE CASCADE)
    private static func removeGenreCheck(_ dbQueue: DatabaseQueue) throws {
        var migrator = DatabaseMigrator()
        migrator.registerMigration("removeGenreCheck") { db in
            guard var sql = try String.fetchOne(db, sql: "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'games'"),
                  let check = sql.range(of: #"\s*CHECK\s*\(\s*genre\s+IN\s*\([^)]*\)\s*\)"#, options: .regularExpression)
            else { return }     // ไม่มี CHECK แล้ว → ไม่ต้องทำอะไร
            sql.removeSubrange(check)
            guard let name = sql.range(of: "games") else { return }
            sql.replaceSubrange(name, with: "games_new")

            // จำเลข id ล่าสุดไว้ จะได้ไม่เอา id ของเกมที่ลบไปแล้วกลับมาใช้ซ้ำ
            let lastId = try Int64.fetchOne(db, sql: "SELECT seq FROM sqlite_sequence WHERE name = 'games'")

            try db.execute(sql: sql)
            try db.execute(sql: "INSERT INTO games_new SELECT * FROM games")
            try db.execute(sql: "DROP TABLE games")
            try db.execute(sql: "ALTER TABLE games_new RENAME TO games")
            if let lastId {
                try db.execute(sql: "DELETE FROM sqlite_sequence WHERE name = 'games'")
                try db.execute(sql: "INSERT INTO sqlite_sequence (name, seq) VALUES ('games', ?)", arguments: [lastId])
            }
        }
        try migrator.migrate(dbQueue)
    }

    // ไฟล์ .db ที่ฝังมากับแอปเป็นแบบ "อ่านอย่างเดียว" เขียนข้อมูลใหม่ไม่ได้
    // เลยต้องคัดลอกไปไว้ในโฟลเดอร์ของเครื่องก่อน (ทำแค่ครั้งแรกที่เปิดแอป)
    static func copyDatabaseIfNeeded() throws -> String {
        // หาโฟลเดอร์ Application Support ของแอป (โฟลเดอร์เก็บข้อมูลของแอปในเครื่อง)
        let folder = try FileManager.default.url(for: .applicationSupportDirectory,
                                                 in: .userDomainMask,
                                                 appropriateFor: nil,
                                                 create: true)          // ถ้ายังไม่มีโฟลเดอร์ ให้สร้าง
        let target = folder.appendingPathComponent(fileName)            // ที่อยู่ไฟล์ปลายทาง เช่น .../test.db

        // ถ้ายังไม่เคยคัดลอก (ไฟล์ยังไม่มี)
        if !FileManager.default.fileExists(atPath: target.path) {
            // หาไฟล์ต้นฉบับที่ฝังมากับแอป (ถ้าไม่เจอ → แจ้ง error แทนการแครช)
            guard let source = Bundle.main.url(forResource: fileName, withExtension: nil) else {
                throw AppError.databaseMissing
            }
            // คัดลอกไปที่ปลายทาง
            try FileManager.default.copyItem(at: source, to: target)
        }
        return target.path      // ส่งที่อยู่ไฟล์กลับไป
    }

    // แปลงรหัสผ่านเป็น hash (ข้อความยาวที่ย้อนกลับเป็นรหัสจริงไม่ได้)
    // เช่น "test1234" → "937e8d5f..."  เราเก็บแค่ hash ในฐานข้อมูล ไม่เก็บรหัสจริง
    static func hashPassword(_ password: String) -> String {
        let digest = SHA256.hash(data: Data(password.utf8))                // คำนวณ SHA-256
        return digest.map { String(format: "%02x", $0) }.joined()          // แปลงเป็นตัวอักษร 0-9 a-f
    }

    // SQL ส่วนหัวที่ใช้ซ้ำหลายฟังก์ชัน:
    // ดึงข้อมูลเกม (g.*) + ชื่อ developer + คะแนนเฉลี่ย + จำนวนรีวิว
    //   JOIN users      = ต่อกับตาราง users เพื่อเอาชื่อคนทำเกม
    //   LEFT JOIN reviews = ต่อกับตาราง reviews (LEFT = เกมที่ยังไม่มีรีวิวก็ยังแสดง)
    //   AVG(...)  = หาค่าเฉลี่ย,  COUNT(...) = นับจำนวน
    //   AS ชื่อ   = ตั้งชื่อคอลัมน์ผลลัพธ์ (ต้องตรงกับ CodingKeys ใน GameSummary)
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

    // Home Feed: เกมทั้งหมด เกมใหม่ล่าสุดอยู่บนสุด
    // throws = อาจเกิด error ได้ คนเรียกต้องใส่ try
    // -> [GameSummary] = คืนค่าเป็น "รายการเกม"
    func fetchLatestGames() throws -> [GameSummary] {
        let sql = gameSummarySQL + """
             GROUP BY g.game_id
             ORDER BY g.created_at DESC
            """
        // GROUP BY = รวมรีวิวของเกมเดียวกันเป็น 1 แถว (เพื่อหาค่าเฉลี่ย)
        // ORDER BY ... DESC = เรียงจากใหม่ไปเก่า

        // dbQueue.read = เปิดฐานข้อมูลแบบ "อ่านอย่างเดียว"
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: sql)      // รัน SQL แล้วแปลงทุกแถวเป็น GameSummary
        }
    }

    // Explore: ค้นหาชื่อ + กรองประเภท + เรียงลำดับ
    //   text  = คำค้นหา ("" = ไม่ค้นหา แสดงทั้งหมด)
    //   genre = ประเภทเกม (nil = ทุกประเภท)
    //   sort  = "Latest" (ใหม่สุด) หรือ "Highest Rated" (คะแนนสูงสุด)
    // = "" / = nil / = "Latest" คือค่าเริ่มต้น ถ้าไม่ส่งมาจะใช้ค่านี้
    func searchGames(text: String = "", genre: String? = nil, sort: String = "Latest") throws -> [GameSummary] {
        // LIKE '%คำ%' = หาชื่อที่ "มีคำนี้อยู่ข้างใน"
        // ? = ช่องว่างไว้ใส่ค่าทีหลัง (กันโดนแฮกแบบ SQL Injection)
        var sql = gameSummarySQL + " WHERE g.title LIKE ?"
        var arguments: [String] = ["%\(text)%"]            // ค่าที่จะใส่แทน ? ตามลำดับ

        // ถ้าเลือกประเภทเกม → เพิ่มเงื่อนไขกรอง
        if let genre {
            sql += " AND g.genre = ?"
            arguments.append(genre)
        }

        sql += " GROUP BY g.game_id"

        // เลือกวิธีเรียง
        if sort == "Highest Rated" {
            // avg_rating IS NULL ไว้ก่อน = เกมที่ยังไม่มีรีวิวไปอยู่ท้ายสุด
            sql += " ORDER BY avg_rating IS NULL, avg_rating DESC"
        } else {
            sql += " ORDER BY g.created_at DESC"
        }

        // คัดลอกค่าใส่ let ก่อนส่งเข้า dbQueue (Swift บังคับให้ค่าที่ส่งเข้าไปห้ามเปลี่ยนแล้ว)
        let finalSQL = sql
        let finalArguments = StatementArguments(arguments)
        return try dbQueue.read { db in
            try GameSummary.fetchAll(db, sql: finalSQL, arguments: finalArguments)
        }
    }

    // MARK: - Developer (Explore Dev)

    // Explore Dev: ค้นหา Developer จากชื่อ + สรุปจำนวนเกม คะแนนเฉลี่ย และจำนวนรีวิว
    //   text = คำค้นหา ("" = แสดง Developer ทุกคน)
    //   ใช้ LEFT JOIN เพื่อให้ Developer ที่ยังไม่มีเกมหรือยังไม่มีรีวิวแสดงด้วย
    //   ใช้ COUNT(DISTINCT g.game_id) เพื่อนับจำนวนเกมไม่ให้ซ้ำซ้อนจากตาราง reviews
    func searchDevelopers(text: String = "") throws -> [DeveloperSummary] {
        let sql = """
            SELECT u.user_id,
                   u.username,
                   COUNT(DISTINCT g.game_id) AS game_count,
                   AVG(r.rating)             AS avg_rating,
                   COUNT(r.review_id)        AS review_count
            FROM users u
            LEFT JOIN games g   ON g.user_id = u.user_id
            LEFT JOIN reviews r ON r.game_id = g.game_id
            WHERE u.role = 'developer'
              AND u.username LIKE ?
            GROUP BY u.user_id
            ORDER BY game_count DESC, u.username ASC
            """
        let keyword = "%\(text)%"
        return try dbQueue.read { db in
            try DeveloperSummary.fetchAll(db, sql: sql, arguments: [keyword])
        }
    }

    // Hidden Gems: เกมดีที่ยังไม่ค่อยมีคนรู้จัก
    // เกณฑ์ = มีรีวิว 1-5 รีวิว (ยังไม่ดัง) และคะแนนเฉลี่ย 4.0 ขึ้นไป (แต่ดี)
    func fetchHiddenGems() throws -> [GameSummary] {
        // HAVING = เงื่อนไขหลังรวมกลุ่มแล้ว (ใช้กับ COUNT / AVG)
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

    // Game Details: ข้อมูลเกม 1 เกมจากเลข game_id
    // -> GameSummary? = อาจได้ nil ถ้าไม่มีเกมเลขนี้
    func fetchGame(id: Int64) throws -> GameSummary? {
        let sql = gameSummarySQL + " WHERE g.game_id = ? GROUP BY g.game_id"
        return try dbQueue.read { db in
            try GameSummary.fetchOne(db, sql: sql, arguments: [id])   // fetchOne = เอาแค่ 1 แถว
        }
    }

    // =========================================================
    // MARK: - รีวิว (โดจิใช้)
    // =========================================================

    // รีวิวทั้งหมดของเกม + ชื่อคนเขียน (รีวิวใหม่สุดอยู่บน)
    func fetchReviews(gameId: Int64) throws -> [ReviewWithAuthor] {
        // r.* = ทุกคอลัมน์ของรีวิว, u.username = ชื่อคนเขียน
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

    // รีวิวของ "เรา" ในเกมนี้ (nil = ยังไม่เคยรีวิว)
    // ใช้ตอนเปิดฟอร์มแก้รีวิว จะได้เติมดาวและข้อความเดิมไว้ให้
    func fetchMyReview(gameId: Int64, userId: Int64) throws -> Review? {
        try dbQueue.read { db in
            try Review.fetchOne(db, sql: "SELECT * FROM reviews WHERE game_id = ? AND user_id = ?",
                                arguments: [gameId, userId])
        }
    }

    // เขียนรีวิว: ถ้าเคยรีวิวเกมนี้แล้ว → แก้ของเดิม, ถ้ายังไม่เคย → เพิ่มใหม่
    // ค้นรีวิวเดิมด้วย game_id + user_id ของ "คนที่ล็อกอินอยู่" เสมอ
    // → แก้ได้เฉพาะรีวิวของตัวเอง (ฐานข้อมูลก็กันซ้ำด้วย UNIQUE(game_id, user_id))
    func saveReview(gameId: Int64, userId: Int64, rating: Int, comment: String?) throws {
        // ดาวต้องอยู่ระหว่าง 1-5
        if rating < 1 || rating > 5 {
            throw AppError.invalidRating        // throw = ส่ง error กลับไปให้คนเรียก
        }
        // dbQueue.write = เปิดฐานข้อมูลแบบ "เขียนได้"
        try dbQueue.write { db in
            // หารีวิวเดิมของคนนี้ในเกมนี้
            var review = try Review.fetchOne(db, sql: "SELECT * FROM reviews WHERE game_id = ? AND user_id = ?",
                                             arguments: [gameId, userId])
            if review != nil {
                // เคยรีวิวแล้ว → แก้ไข
                review!.rating = rating         // ! = มั่นใจว่าไม่ใช่ nil (เพราะเพิ่งเช็กไป)
                review!.comment = comment
                try review!.update(db)          // บันทึกการแก้ไขลงฐานข้อมูล (UPDATE)
            } else {
                // ยังไม่เคยรีวิว → สร้างรีวิวใหม่
                var newReview = Review(gameId: gameId, userId: userId,
                                       rating: rating, comment: comment, createdAt: Date())
                try newReview.insert(db)        // เพิ่มลงฐานข้อมูล (INSERT)
            }
        }
    }

    // =========================================================
    // MARK: - Bookmark (บันทึกเกม)
    // =========================================================

    // เกมนี้ถูกบันทึกไว้หรือยัง (ใช้เปลี่ยนไอคอนปุ่มบุ๊กมาร์ก)
    func isBookmarked(userId: Int64, gameId: Int64) throws -> Bool {
        try dbQueue.read { db in
            // COUNT(*) = นับว่ามีกี่แถว, ?? 0 = ถ้าได้ nil ให้ถือว่าเป็น 0
            let count = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM bookmarks WHERE user_id = ? AND game_id = ?",
                                         arguments: [userId, gameId]) ?? 0
            return count > 0    // มีมากกว่า 0 แถว = บันทึกไว้แล้ว
        }
    }

    // เอาเกมออกจากรายการที่บันทึกไว้ (ใช้ในหน้า Bookmarks)
    func removeBookmark(userId: Int64, gameId: Int64) throws {
        try dbQueue.write { db in
            try db.execute(sql: "DELETE FROM bookmarks WHERE user_id = ? AND game_id = ?",
                           arguments: [userId, gameId])
        }
    }

    // ปุ่มบุ๊กมาร์ก: กดครั้งแรก = บันทึก, กดอีกครั้ง = ยกเลิก
    // คืนค่า true = ตอนนี้บันทึกอยู่, false = ยกเลิกแล้ว
    func toggleBookmark(userId: Int64, gameId: Int64) throws -> Bool {
        if try isBookmarked(userId: userId, gameId: gameId) {
            // บันทึกไว้แล้ว → ลบออก
            try dbQueue.write { db in
                try db.execute(sql: "DELETE FROM bookmarks WHERE user_id = ? AND game_id = ?",
                               arguments: [userId, gameId])
            }
            return false
        } else {
            // ยังไม่บันทึก → เพิ่มใหม่
            try dbQueue.write { db in
                var bookmark = Bookmark(userId: userId, gameId: gameId, createdAt: Date())
                try bookmark.insert(db)
            }
            return true
        }
    }

    // หน้า Bookmarks: เกมที่ผู้ใช้บันทึกไว้ (บันทึกล่าสุดอยู่บน)
    func fetchBookmarkedGames(userId: Int64) throws -> [GameSummary] {
        // JOIN bookmarks = เอาเฉพาะเกมที่อยู่ในตาราง bookmarks ของคนนี้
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
    // MARK: - ผู้ใช้ (Chakawee ใช้ ในหน้า Login / Register)
    // =========================================================

    // Login: หาผู้ใช้ที่ชื่อ (หรืออีเมล) และรหัสผ่านตรงกัน
    // คืนค่า User ถ้าเจอ, nil ถ้าชื่อหรือรหัสผ่านผิด
    func login(usernameOrEmail: String, password: String) throws -> User? {
        let name = usernameOrEmail.lowercased()               // ทำเป็นตัวพิมพ์เล็ก (Player1 = player1)
        let hash = DatabaseManager.hashPassword(password)     // แปลงรหัสที่พิมพ์เป็น hash ก่อนเทียบ
        return try dbQueue.read { db in
            // LOWER(username) = ทำชื่อในฐานข้อมูลเป็นตัวพิมพ์เล็กก่อนเทียบ
            try User.fetchOne(db, sql: """
                SELECT * FROM users
                WHERE (LOWER(username) = ? OR email = ?) AND password = ?
                """, arguments: [name, name, hash])
        }
    }

    // Register: สมัครสมาชิกใหม่ (role = "player" หรือ "developer")
    func register(username: String, email: String, password: String, role: String) throws -> User {
        // ต้องกรอกครบทุกช่อง
        if username.isEmpty || email.isEmpty || password.isEmpty {
            throw AppError.emptyField
        }
        let mail = email.lowercased()                         // เก็บอีเมลเป็นตัวพิมพ์เล็กเสมอ
        let hash = DatabaseManager.hashPassword(password)     // แปลงรหัสผ่านเป็น hash

        return try dbQueue.write { db in
            // 1) เช็กชื่อซ้ำ: นับว่ามีคนใช้ชื่อนี้กี่คน
            let sameName = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM users WHERE LOWER(username) = ?",
                                            arguments: [username.lowercased()]) ?? 0
            if sameName > 0 { throw AppError.usernameTaken }

            // 2) เช็กอีเมลซ้ำ
            let sameEmail = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM users WHERE email = ?",
                                             arguments: [mail]) ?? 0
            if sameEmail > 0 { throw AppError.emailTaken }

            // 3) ไม่ซ้ำ → สร้างผู้ใช้ใหม่แล้วบันทึก
            var user = User(username: username, email: mail,
                            password: hash,
                            role: role, createdAt: Date())
            try user.insert(db)     // หลังบรรทัดนี้ user.id จะมีเลขแล้ว (จาก didInsert)
            return user
        }
    }

    // ดึงข้อมูลผู้ใช้จากเลข user_id (AuthManager ใช้ตอนเปิดแอปใหม่)
    func fetchUser(id: Int64) throws -> User? {
        try dbQueue.read { db in
            try User.fetchOne(db, key: id)      // key = ค้นด้วย Primary Key (user_id)
        }
    }

    // นับว่าผู้ใช้คนนี้เขียนรีวิวไปกี่รีวิว (ใช้โชว์ในหน้า Profile)
    func countReviews(userId: Int64) throws -> Int {
        try dbQueue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM reviews WHERE user_id = ?",
                             arguments: [userId]) ?? 0
        }
    }

    // =========================================================
    // MARK: - เกมของ Developer (Chakawee ใช้ ในหน้า My Games)
    // =========================================================

    // My Games: เกมทั้งหมดที่ developer คนนี้โพสต์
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

    // Create Game Form: โพสต์เกมใหม่
    // แยกสิทธิ์ Player/Dev ที่ "ฐานข้อมูล" ด้วย ไม่ใช่แค่ซ่อนปุ่มในหน้าจอ
    // → ต่อให้มีคนเรียกฟังก์ชันนี้ด้วย id ของ Player ก็โพสต์ไม่ได้
    // trailerURL มีค่าเริ่มต้น nil → โค้ดเดิมที่ไม่ได้ส่งมาก็ยังใช้ได้
    func createGame(developerId: Int64, title: String, genre: String,
                    coverURL: String?, itchURL: String, trailerURL: String? = nil) throws -> Game {
        // ชื่อเกมและลิงก์ itch.io ต้องกรอก
        if title.isEmpty || itchURL.isEmpty {
            throw AppError.emptyField
        }
        return try dbQueue.write { db in
            let role = try String.fetchOne(db, sql: "SELECT role FROM users WHERE user_id = ?",
                                           arguments: [developerId])
            if role != "developer" { throw AppError.notDeveloper }

            var game = Game(userId: developerId, title: title, genre: genre,
                            coverURL: coverURL, itchURL: itchURL, createdAt: Date(),
                            trailerURL: trailerURL)
            try game.insert(db)     // บันทึกเกมลงตาราง games
            return game
        }
    }

    // Delete Game: ลบเกม
    // รีวิวและบุ๊กมาร์กของเกมนี้จะถูกลบตามไปเอง
    // เพราะใน schema.sql ตั้ง ON DELETE CASCADE ไว้
    // ownerId = คนที่กดลบ (หน้า My Games ส่งมาเสมอ) → ลบได้เฉพาะเกมของตัวเอง
    // ownerId = nil ใช้ในเทสเท่านั้น
    func deleteGame(id: Int64, ownerId: Int64? = nil) throws {
        try dbQueue.write { db in
            if let ownerId {
                let owner = try Int64.fetchOne(db, sql: "SELECT user_id FROM games WHERE game_id = ?",
                                               arguments: [id])
                if owner != ownerId { throw AppError.notOwner }
            }
            _ = try Game.deleteOne(db, key: id)     // _ = ไม่สนใจค่าที่คืนมา
        }
    }

    // Edit Game: แก้ไขข้อมูลเกม (เฉพาะ Developer เจ้าของเกม)
    // ownerId = คนที่กดบันทึก (บังคับส่ง) → ไม่ใช่เจ้าของ หรือเป็น Player = ไม่อัปเดต
    // UPDATE เฉพาะช่องที่แก้ได้ → user_id และ created_at คงเดิม
    func updateGame(id: Int64, ownerId: Int64, title: String, genre: String,
                    coverURL: String?, itchURL: String, trailerURL: String?) throws {
        if title.isEmpty || itchURL.isEmpty {
            throw AppError.emptyField
        }
        try dbQueue.write { db in
            let role = try String.fetchOne(db, sql: "SELECT role FROM users WHERE user_id = ?",
                                           arguments: [ownerId])
            let owner = try Int64.fetchOne(db, sql: "SELECT user_id FROM games WHERE game_id = ?",
                                           arguments: [id])
            if role != "developer" || owner != ownerId { throw AppError.notOwner }

            try db.execute(sql: """
                UPDATE games SET title = ?, genre = ?, cover_url = ?, itch_url = ?, trailer_url = ?
                WHERE game_id = ?
                """, arguments: [title, genre, coverURL, itchURL, trailerURL, id])
        }
    }
}
