//
//  BookmarksTests.swift
//  IndieNestTests
//
//  ไฟล์นี้คืออะไร:
//  เทสของ Issue #4 — หน้า Bookmarks (เกมที่บันทึกไว้)
//  รันเทสใน Xcode: กด ⌘U
//

import Foundation          // ชุดคำสั่งพื้นฐาน
import Testing             // ชุดคำสั่งเขียนเทสของ Apple
@testable import IndieNest // ดึงโค้ดของแอปมาทดสอบ

@MainActor
struct BookmarksTests {

    // คัดลอก test.db มาใหม่ทุกเทส
    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("bookmarks-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)
    }

    // เทส: รายการที่บันทึกไว้ตรงกับข้อมูลทดสอบ (player1 = 2 เกม, player2 = 1 เกม, player3 = ไม่มี)
    @Test func bookmarkedGamesPerUser() throws {
        let db = try makeDatabase()
        #expect(Set(try db.fetchBookmarkedGames(userId: 1).map { $0.title }) == ["Horror Game", "Puzzle Game"])
        #expect(try db.fetchBookmarkedGames(userId: 2).map { $0.title } == ["Action Game"])
        #expect(try db.fetchBookmarkedGames(userId: 3).isEmpty)
    }

    // เทส: กดเอาออกแล้วเกมหายจากรายการ และไม่กระทบคนอื่น
    @Test func removeBookmark() throws {
        let db = try makeDatabase()
        try db.removeBookmark(userId: 1, gameId: 1)
        #expect(try db.fetchBookmarkedGames(userId: 1).map { $0.title } == ["Puzzle Game"])
        #expect(try db.isBookmarked(userId: 1, gameId: 1) == false)
        #expect(try db.fetchBookmarkedGames(userId: 2).count == 1)     // ของ player2 ยังอยู่
    }

    // เทส: เอาออกเกมที่ไม่ได้บันทึกไว้ → ไม่ error และไม่มีอะไรเปลี่ยน
    @Test func removeBookmarkThatDoesNotExist() throws {
        let db = try makeDatabase()
        try db.removeBookmark(userId: 3, gameId: 5)
        #expect(try db.fetchBookmarkedGames(userId: 3).isEmpty)
    }

    // เทส: บันทึกเกมใหม่แล้วขึ้นบนสุดของรายการ (บันทึกล่าสุดอยู่บน)
    @Test func newestBookmarkFirst() throws {
        let db = try makeDatabase()
        _ = try db.toggleBookmark(userId: 1, gameId: 5)
        #expect(try db.fetchBookmarkedGames(userId: 1).first?.title == "Other Game")
    }
}
