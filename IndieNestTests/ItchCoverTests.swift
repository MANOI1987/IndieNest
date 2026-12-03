//
//  ItchCoverTests.swift
//  IndieNestTests
//
//  เทสการหาลิงก์รูปปกจากหน้า itch.io (ใช้ HTML ตัวอย่าง ไม่ต้องต่อเน็ต)
//

import Testing
@testable import IndieNest

@MainActor
struct ItchCoverTests {

    // เทส: แบบที่ itch.io ใช้จริง (content อยู่ก่อน property)
    @Test func contentBeforeProperty() {
        let html = #"<head><meta content="https://img.itch.zone/abc/original/x.png" property="og:image"/></head>"#
        #expect(ItchCoverFetcher.coverURL(fromHTML: html) == "https://img.itch.zone/abc/original/x.png")
    }

    // เทส: แบบ property อยู่ก่อน content และแปลง &amp; กลับเป็น &
    @Test func propertyBeforeContent() {
        let html = #"<meta property="og:image" content="https://img.itch.zone/a.png?w=1&amp;h=2">"#
        #expect(ItchCoverFetcher.coverURL(fromHTML: html) == "https://img.itch.zone/a.png?w=1&h=2")
    }

    // เทส: หน้าเว็บไม่มีรูปปก → nil (แอปจะโชว์ไอคอน 🎮 แทน)
    @Test func noCoverImage() {
        #expect(ItchCoverFetcher.coverURL(fromHTML: "<html><title>Game</title></html>") == nil)
    }
}
