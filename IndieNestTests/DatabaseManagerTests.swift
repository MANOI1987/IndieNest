//
//  DatabaseManagerTests.swift
//  IndieNestTests
//
//  ทดสอบ DatabaseManager กับสำเนาของ test.db (ไม่แตะฐานข้อมูลจริงของแอป)
//

import Foundation
import Testing
@testable import IndieNest

@MainActor
struct DatabaseManagerTests {

    /// เปิดสำเนา test.db ใหม่ทุกครั้ง ข้อมูลจะได้เหมือนเดิมทุกเทส
    func makeDatabase() throws -> DatabaseManager {
        let source = try #require(Bundle.main.url(forResource: "test", withExtension: "db"))
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("indienest-test-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)
    }

    @Test func latestGamesNewestFirst() throws {
        let db = try makeDatabase()
        let games = try db.fetchLatestGames()
        #expect(games.count == 5)
        #expect(games.first?.game.title == "Other Game")
        #expect(games.first?.developerName == "dev2")
    }

    @Test func averageRatingAndCount() throws {
        let db = try makeDatabase()
        let horror = try #require(try db.fetchGame(id: 1))
        #expect(horror.reviewCount == 6)
        #expect(horror.ratingText == "4.5")
        let action = try #require(try db.fetchGame(id: 4))
        #expect(action.reviewCount == 0)
        #expect(action.averageRating == nil)
    }

    @Test func hiddenGems() throws {
        let db = try makeDatabase()
        let titles = Set(try db.fetchHiddenGems().map(\.game.title))
        #expect(titles == ["Puzzle Game", "Other Game"])
    }

    @Test func searchFilterAndSort() throws {
        let db = try makeDatabase()
        #expect(try db.searchGames(text: "puzzle").map(\.game.title) == ["Puzzle Game"])
        #expect(try db.searchGames(genre: .horror).map(\.game.title) == ["Horror Game"])
        let best = try db.searchGames(sort: .highestRated)
        #expect(best.last?.game.title == "Action Game")   // ไม่มีรีวิว อยู่ท้ายสุด
    }

    @Test func loginWithTestAccounts() throws {
        let db = try makeDatabase()
        #expect(try db.login(usernameOrEmail: "player1", password: "test1234")?.role == .player)
        #expect(try db.login(usernameOrEmail: "dev1@test.com", password: "test1234")?.role == .developer)
        #expect(try db.login(usernameOrEmail: "player1", password: "wrong") == nil)
    }

    @Test func registerRejectsDuplicates() throws {
        let db = try makeDatabase()
        let user = try db.register(username: "newbie", email: "New@Test.com", password: "pw", role: .player)
        #expect(user.id != nil)
        #expect(try db.login(usernameOrEmail: "new@test.com", password: "pw")?.username == "newbie")
        #expect(throws: AppError.usernameTaken) {
            try db.register(username: "player1", email: "x@test.com", password: "pw", role: .player)
        }
        #expect(throws: AppError.emailTaken) {
            try db.register(username: "someone", email: "dev1@test.com", password: "pw", role: .player)
        }
    }

    @Test func reviewIsOnePerUserAndEditable() throws {
        let db = try makeDatabase()
        try db.saveReview(gameId: 4, userId: 1, rating: 3, comment: "พอใช้")
        try db.saveReview(gameId: 4, userId: 1, rating: 5, comment: "แก้แล้ว สนุก")
        let reviews = try db.fetchReviews(gameId: 4)
        #expect(reviews.count == 1)
        #expect(reviews.first?.review.rating == 5)
        #expect(reviews.first?.username == "player1")
        #expect(throws: AppError.invalidRating) {
            try db.saveReview(gameId: 4, userId: 1, rating: 6, comment: nil)
        }
    }

    @Test func toggleBookmark() throws {
        let db = try makeDatabase()
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)
        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == true)
        #expect(try db.isBookmarked(userId: 1, gameId: 5))
        #expect(try db.fetchBookmarkedGames(userId: 1).first?.game.title == "Other Game")
        #expect(try db.toggleBookmark(userId: 1, gameId: 5) == false)
        #expect(try db.fetchBookmarkedGames(userId: 1).count == 2)
    }

    @Test func createAndDeleteGame() throws {
        let db = try makeDatabase()
        let game = try db.createGame(developerId: 7, title: "New Game", genre: .puzzle,
                                     coverURL: "", itchURL: "https://test.itch.io/new")
        #expect(try db.fetchLatestGames().first?.game.title == "New Game")
        #expect(try db.fetchGames(developerId: 7).count == 3)

        try db.deleteGame(id: 1)   // Horror Game มี 6 รีวิว + 1 บุ๊กมาร์ก
        #expect(try db.fetchGame(id: 1) == nil)
        #expect(try db.fetchReviews(gameId: 1).isEmpty)
        #expect(try db.fetchBookmarkedGames(userId: 1).map(\.game.title) == ["Puzzle Game"])
        _ = game
    }
}
