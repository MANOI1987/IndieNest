//
//  TrailerTests.swift
//  IndieNestTests
//
//  เทสลิงก์ตัวอย่างเกม YouTube: บันทึกลงฐานข้อมูล + ดึง Video ID
//

import Foundation
import Testing
@testable import IndieNest

@MainActor
struct TrailerTests {

    func makeDatabase() throws -> DatabaseManager {
        let source = Bundle.main.url(forResource: "test.db", withExtension: nil)!
        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent("trailer-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: source, to: copy)
        return try DatabaseManager(path: copy.path)     // migration เพิ่มคอลัมน์ trailer_url ให้เอง
    }

    // เทส: บันทึก trailerURL แล้วอ่านกลับได้ / เกมเดิมไม่มี trailer = nil
    @Test func saveAndReadTrailerURL() throws {
        let db = try makeDatabase()
        let game = try db.createGame(developerId: 7, title: "Trailer Game", genre: "Action",
                                     coverURL: nil, itchURL: "https://dev1.itch.io/t",
                                     trailerURL: "https://youtu.be/dQw4w9WgXcQ")
        #expect(try db.fetchGame(id: game.id!)?.trailerURL == "https://youtu.be/dQw4w9WgXcQ")
        #expect(try db.fetchGame(id: 1)?.trailerURL == nil)
    }

    // เทส: ดึง Video ID ได้ทั้ง 4 รูปแบบ และลิงก์ที่ไม่ใช่ YouTube = nil
    @Test func youTubeVideoID() {
        #expect(YouTubeLink.videoID(from: "https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=5") == "dQw4w9WgXcQ")
        #expect(YouTubeLink.videoID(from: "https://youtu.be/dQw4w9WgXcQ") == "dQw4w9WgXcQ")
        #expect(YouTubeLink.videoID(from: "https://youtube.com/shorts/abc_123-XY") == "abc_123-XY")
        #expect(YouTubeLink.videoID(from: "https://www.youtube.com/embed/dQw4w9WgXcQ?rel=0") == "dQw4w9WgXcQ")
        #expect(YouTubeLink.videoID(from: "https://vimeo.com/12345") == nil)
        #expect(YouTubeLink.webURL(from: "youtu.be/dQw4w9WgXcQ")?.absoluteString == "https://youtu.be/dQw4w9WgXcQ")
        #expect(YouTubeLink.webURL(from: "javascript:alert(1)") == nil)
        #expect(YouTubeLink.thumbnailURL(for: "https://youtu.be/dQw4w9WgXcQ")?.absoluteString
                == "https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg")
    }
}
