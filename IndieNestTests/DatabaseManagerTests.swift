//
//  DatabaseManagerTests.swift
//  IndieNestTests
//
//  ไฟล์นี้คืออะไร:
//  "เทสอัตโนมัติ" ของ DatabaseManager — โปรแกรมที่คอยเช็กว่าฟังก์ชันทำงานถูกต้อง
//  ใช้สำเนาของ test.db ทุกครั้ง จะได้ไม่แตะข้อมูลจริงของแอป
//  รันเทสใน Xcode: กด ⌘U  (ผ่าน = เครื่องหมายถูกสีเขียว ✅)
//
//  คำที่ใช้:
//    @Test        = บอกว่าฟังก์ชันนี้คือเทส 1 ข้อ
//    #expect(...) = "คาดว่า..." ถ้าในวงเล็บไม่จริง เทสข้อนั้นจะไม่ผ่าน
//

import Foundation          // ชุดคำสั่งพื้นฐาน
import Testing             // ชุดคำสั่งเขียนเทสของ Apple
@testable import IndieNest // ดึงโค้ดของแอปมาทดสอบ

@MainActor                      // รันเทสบนเธรดหลัก (เหมือนตัวแอป)
struct DatabaseManagerTests {

    // คัดลอก test.db มาใหม่ทุกเทส ข้อมูลจะได้เริ่มต้นเหมือนกันทุกครั้ง
    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!   // ไฟล์ต้นฉบับในแอป
        let copy = FileManager.default.temporaryDirectory                           // โฟลเดอร์ไฟล์ชั่วคราว
            .appendingPathComponent("test-\(UUID().uuidString).db")               // ตั้งชื่อไม่ซ้ำ (UUID = รหัสสุ่ม)
        try FileManager.default.copyItem(at: source, to: copy)                      // คัดลอก
        return try DatabaseManager(path: copy.path)                                 // เปิดฐานข้อมูลจากสำเนา
    }

    // เทส: Home Feed ต้องได้ 5 เกม และเกมใหม่สุด (Other Game ของ dev2) อยู่บนสุด
    @Test func homeFeedShowsNewestGameFirst() throws {
        let db = try makeDatabase()
        let games = try db.fetchLatestGames()
        #expect(games.count == 5)
        #expect(games[0].title == "Other Game")
        #expect(games[0].developerName == "dev2")
    }

    // เทส: คะแนนเฉลี่ยและจำนวนรีวิวถูกต้อง (Horror 6 รีวิว เฉลี่ย 4.5 / Action ยังไม่มีรีวิว แสดง "-")
    @Test func averageRatingAndReviewCount() throws {
        let db = try makeDatabase()
        let horror = try db.fetchGame(id: 1)!
        #expect(horror.reviewCount == 6)
        #expect(horror.ratingText == "4.5")

        let action = try db.fetchGame(id: 4)!
        #expect(action.reviewCount == 0)
        #expect(action.ratingText == "-")
    }

    // เทส: Hidden Gems ต้องได้ Puzzle Game กับ Other Game (รีวิวน้อยแต่คะแนน ≥ 4)
    @Test func hiddenGems() throws {
        let db = try makeDatabase()
        let titles = try db.fetchHiddenGems().map { $0.title }
        #expect(Set(titles) == ["Puzzle Game", "Other Game"])
    }

    // เทส: ค้นหาชื่อ, กรองประเภท, เรียงคะแนนสูงสุด
    @Test func searchFilterAndSort() throws {
        let db = try makeDatabase()
        #expect(try db.searchGames(text: "puzzle").map { $0.title } == ["Puzzle Game"])
        #expect(try db.searchGames(genre: "Horror").map { $0.title } == ["Horror Game"])
        let best = try db.searchGames(sort: "Highest Rated")
        #expect(best.last?.title == "Action Game")   // ยังไม่มีรีวิว ต้องอยู่ท้ายสุด
    }

    // เทส: Explore Dev ค้นหาชื่อ Developer ได้เฉพาะ role = developer และนับเกม/เรตติ้งถูกต้อง
    @Test func searchDevelopers() throws {
        let db = try makeDatabase()

        // ไม่ใส่คำค้นหา → ได้ Developer ครบทั้ง 2 คน (เรียงตามจำนวนเกมมากไปน้อย: dev2 มี 3 เกม, dev1 มี 2 เกม)
        let allDevs = try db.searchDevelopers()
        #expect(allDevs.map { $0.username } == ["dev2", "dev1"])

        // เช็กสถิติของ dev2 (3 เกม, 4 รีวิว, เฉลี่ย 3.5) และ dev1 (2 เกม, 8 รีวิว, เฉลี่ย 4.5)
        #expect(allDevs[0].gameCount == 3)
        #expect(allDevs[0].reviewCount == 4)
        #expect(allDevs[0].ratingText == "3.5")

        #expect(allDevs[1].gameCount == 2)
        #expect(allDevs[1].reviewCount == 8)
        #expect(allDevs[1].ratingText == "4.5")

        // ค้นหาจากชื่อ (รองรับพิมพ์เล็ก/พิมพ์ใหญ่ และไม่ติด player)
        #expect(try db.searchDevelopers(text: "dev1").map { $0.username } == ["dev1"])
        #expect(try db.searchDevelopers(text: "DEV2").map { $0.username } == ["dev2"])
        #expect(try db.searchDevelopers(text: "player").isEmpty)
        #expect(try db.searchDevelopers(text: "nobody").isEmpty)

        // Developer ที่เพิ่งสมัครใหม่และยังไม่มีเกม ต้องค้นหาเจอด้วยค่าเริ่มต้น (0 เกม, "-")
        _ = try db.register(username: "freshdev", email: "fresh@test.com", password: "pw", role: "developer")
        let fresh = try db.searchDevelopers(text: "fresh")
        #expect(fresh.count == 1)
        #expect(fresh[0].username == "freshdev")
        #expect(fresh[0].gameCount == 0)
        #expect(fresh[0].reviewCount == 0)
        #expect(fresh[0].ratingText == "-")
    }

    // เทส: Login ด้วยชื่อหรืออีเมลได้ และรหัสผิดต้องเข้าไม่ได้
    @Test func login() throws {
        let db = try makeDatabase()
        #expect(try db.login(usernameOrEmail: "player1", password: "test1234")?.role == "player")
        #expect(try db.login(usernameOrEmail: "dev1@test.com", password: "test1234")?.role == "developer")
        #expect(try db.login(usernameOrEmail: "player1", password: "wrong") == nil)
    }

    // เทส: สมัครสมาชิกได้ และชื่อ/อีเมลซ้ำต้องสมัครไม่ได้
    @Test func registerAndDuplicateCheck() throws {
        let db = try makeDatabase()
        let user = try db.register(username: "newbie", email: "New@Test.com", password: "pw", role: "player")
        #expect(user.id != nil)
        #expect(try db.login(usernameOrEmail: "new@test.com", password: "pw")?.username == "newbie")

        #expect(throws: AppError.self) {
            try db.register(username: "player1", email: "x@test.com", password: "pw", role: "player")
        }
        #expect(throws: AppError.self) {
            try db.register(username: "someone", email: "dev1@test.com", password: "pw", role: "player")
        }
    }

    // เทส: 1 คนรีวิวเกมเดียวได้ 1 ครั้ง (รีวิวซ้ำ = แก้ของเดิม) และให้ดาวเกิน 5 ไม่ได้
    @Test func reviewOncePerUserAndCanEdit() throws {
        let db = try makeDatabase()
        try db.saveReview(gameId: 4, userId: 1, rating: 3, comment: "พอใช้")
        try db.saveReview(gameId: 4, userId: 1, rating: 5, comment: "แก้แล้ว สนุก")

        let reviews = try db.fetchReviews(gameId: 4)
        #expect(reviews.count == 1)
        #expect(reviews[0].rating == 5)
        #expect(reviews[0].username == "player1")

        #expect(throws: AppError.self) {
            try db.saveReview(gameId: 4, userId: 1, rating: 6, comment: nil)
        }
    }

    // เทส: กดบุ๊กมาร์ก 1 ครั้ง = บันทึก, กดอีกครั้ง = ยกเลิก
    @Test func toggleBookmark() throws {
        let db = try makeDatabase()
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)

        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == true)     // บันทึก
        #expect(try db.isBookmarked(userId: 1, gameId: 5))
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 3)

        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == false)    // ยกเลิก
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)
    }

    // เทส: สร้างเกมใหม่แล้วขึ้น Feed / ลบเกมแล้วรีวิวและบุ๊กมาร์กหายตาม
    @Test func createAndDeleteGame() throws {
        let db = try makeDatabase()
        _ = try db.createGame(developerId: 7, title: "New Game", genre: "Puzzle",
                              coverURL: nil, itchURL: "https://test.itch.io/new")
        #expect(try db.fetchLatestGames()[0].title == "New Game")
        #expect(try db.fetchGames(developerId: 7).count == 3)

        try db.deleteGame(id: 1)   // Horror Game มี 6 รีวิว และ 1 บุ๊กมาร์ก
        #expect(try db.fetchGame(id: 1) == nil)
        #expect(try db.fetchReviews(gameId: 1).isEmpty)
        #expect(try db.fetchBookmarkedGames(userId: 1).map { $0.title } == ["Puzzle Game"])
    }
}
