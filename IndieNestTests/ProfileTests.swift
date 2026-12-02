//
//  ProfileTests.swift
//  IndieNestTests
//
//  ไฟล์นี้คืออะไร:
//  เทสของ Issue #3 — หน้า Profile, My Games, ฟอร์มโพสต์เกม
//  รันเทสใน Xcode: กด ⌘U
//

import Foundation          // ชุดคำสั่งพื้นฐาน
import Testing             // ชุดคำสั่งเขียนเทสของ Apple
@testable import IndieNest // ดึงโค้ดของแอปมาทดสอบ

@MainActor
struct ProfileTests {

    // คัดลอก test.db มาใหม่ทุกเทส
    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("profile-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)
    }

    // เทส: นับรีวิวของผู้ใช้ถูกต้อง (player1 เขียน 3 รีวิว, player6 เขียน 1, dev1 ไม่เคยเขียน)
    @Test func countReviewsPerUser() throws {
        let db = try makeDatabase()
        #expect(try db.countReviews(userId: 1) == 3)
        #expect(try db.countReviews(userId: 6) == 1)
        #expect(try db.countReviews(userId: 7) == 0)
    }

    // เทส: My Games ของ dev1 มี 2 เกม, dev2 มี 3 เกม
    @Test func myGamesPerDeveloper() throws {
        let db = try makeDatabase()
        #expect(try db.fetchGames(developerId: 7).map { $0.title }.sorted() == ["Horror Game", "Puzzle Game"])
        #expect(try db.fetchGames(developerId: 8).count == 3)
    }

    // เทส: โพสต์เกมแล้วขึ้นใน My Games, ลบแล้วหายไป
    @Test func postAndDeleteFromMyGames() throws {
        let db = try makeDatabase()
        let game = try db.createGame(developerId: 7, title: "My New Game", genre: "Action",
                                     coverURL: nil, itchURL: "https://dev1.itch.io/new")
        #expect(try db.fetchGames(developerId: 7).count == 3)
        try db.deleteGame(id: game.id!)
        #expect(try db.fetchGames(developerId: 7).count == 2)
    }

    // เทส: ฟอร์มโพสต์เกมเช็กข้อมูลถูกต้อง
    @Test func createGameFormValidation() {
        #expect(CreateGameView.validate(title: "", itchURL: "https://a.itch.io/x") == "กรุณากรอกชื่อเกม")
        #expect(CreateGameView.validate(title: "Game", itchURL: "a.itch.io/x")
                == "ลิงก์ itch.io ต้องขึ้นต้นด้วย http:// หรือ https://")
        #expect(CreateGameView.validate(title: "Game", itchURL: "https://google.com") == "ลิงก์ต้องเป็นของ itch.io")
        #expect(CreateGameView.validate(title: "Game", itchURL: "https://dev1.itch.io/game") == nil)
    }
}
