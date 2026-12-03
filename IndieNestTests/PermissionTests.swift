//
//  PermissionTests.swift
//  IndieNestTests
//
//  เทสการแยกสิทธิ์ Player / Developer ที่ระดับฐานข้อมูล
//

import Foundation
import Testing
@testable import IndieNest

@MainActor
struct PermissionTests {

    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("perm-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)
    }

    // เทส: Player (player1) โพสต์เกมไม่ได้
    @Test func playerCannotCreateGame() throws {
        let db = try makeDatabase()
        #expect(throws: AppError.self) {
            _ = try db.createGame(developerId: 1, title: "Hack", genre: "Other",
                                  coverURL: nil, itchURL: "https://x.itch.io/hack")
        }
        #expect(try db.fetchLatestGames().count == 5)
    }

    // เทส: dev2 ลบเกมของ dev1 ไม่ได้ แต่ dev1 ลบเกมตัวเองได้
    @Test func onlyOwnerCanDeleteGame() throws {
        let db = try makeDatabase()
        #expect(throws: AppError.self) {
            try db.deleteGame(id: 1, ownerId: 8)
        }
        #expect(try db.fetchGame(id: 1) != nil)
        try db.deleteGame(id: 1, ownerId: 7)
        #expect(try db.fetchGame(id: 1) == nil)
    }

    // เทส: dev1 แก้ไขเกมของตัวเองได้
    @Test func ownerCanUpdateGame() throws {
        let db = try makeDatabase()
        try db.updateGame(id: 1, ownerId: 7, title: "New Title", genre: "Puzzle",
                          coverURL: nil, itchURL: "https://x.itch.io/new", trailerURL: nil)
        let game = try #require(try db.fetchGame(id: 1))
        #expect(game.title == "New Title")
        #expect(game.genre == "Puzzle")
        #expect(game.itchURL == "https://x.itch.io/new")
        #expect(game.coverURL == nil)
        #expect(game.trailerURL == nil)
        #expect(game.userId == 7)
    }

    // เทส: dev2 และ Player (player1) แก้ไขเกมของ dev1 ไม่ได้
    @Test func nonOwnerCannotUpdateGame() throws {
        let db = try makeDatabase()
        let originalTitle = try #require(try db.fetchGame(id: 1)).title
        for intruder: Int64 in [8, 1] {
            #expect(throws: AppError.self) {
                try db.updateGame(id: 1, ownerId: intruder, title: "Hack", genre: "Other",
                                  coverURL: nil, itchURL: "https://x.itch.io/hack", trailerURL: nil)
            }
        }
        #expect(try db.fetchGame(id: 1)?.title == originalTitle)
    }
}
