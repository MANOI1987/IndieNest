//
//  DatabaseManagerTests.swift
//  IndieNestTests
//
//  ทดสอบ DatabaseManager กับสำเนาของ test.db (ไม่แตะฐานข้อมูลจริงของแอป)
//  รันเทสใน Xcode: กด ⌘U
//

import Foundation
import Testing
@testable import IndieNest

@MainActor
struct DatabaseManagerTests {

    // คัดลอก test.db มาใหม่ทุกเทส ข้อมูลจะได้เริ่มต้นเหมือนกันทุกครั้ง
    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("test-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)
    }

    @Test func homeFeedShowsNewestGameFirst() throws {
        let db = try makeDatabase()
        let games = try db.fetchLatestGames()
        #expect(games.count == 5)
        #expect(games[0].title == "Other Game")
        #expect(games[0].developerName == "dev2")
    }

    @Test func averageRatingAndReviewCount() throws {
        let db = try makeDatabase()
        let horror = try db.fetchGame(id: 1)!
        #expect(horror.reviewCount == 6)
        #expect(horror.ratingText == "4.5")

        let action = try db.fetchGame(id: 4)!
        #expect(action.reviewCount == 0)
        #expect(action.ratingText == "-")
    }

    @Test func hiddenGems() throws {
        let db = try makeDatabase()
        let titles = try db.fetchHiddenGems().map { $0.title }
        #expect(Set(titles) == ["Puzzle Game", "Other Game"])
    }

    @Test func searchFilterAndSort() throws {
        let db = try makeDatabase()
        #expect(try db.searchGames(text: "puzzle").map { $0.title } == ["Puzzle Game"])
        #expect(try db.searchGames(genre: "Horror").map { $0.title } == ["Horror Game"])
        let best = try db.searchGames(sort: "Highest Rated")
        #expect(best.last?.title == "Action Game")   // ยังไม่มีรีวิว ต้องอยู่ท้ายสุด
    }

    @Test func login() throws {
        let db = try makeDatabase()
        #expect(try db.login(usernameOrEmail: "player1", password: "test1234")?.role == "player")
        #expect(try db.login(usernameOrEmail: "dev1@test.com", password: "test1234")?.role == "developer")
        #expect(try db.login(usernameOrEmail: "player1", password: "wrong") == nil)
    }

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

    @Test func toggleBookmark() throws {
        let db = try makeDatabase()
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)

        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == true)     // บันทึก
        #expect(try db.isBookmarked(userId: 1, gameId: 5))
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 3)

        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == false)    // ยกเลิก
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)
    }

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
