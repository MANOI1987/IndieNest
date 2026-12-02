//
//  DatabaseTestView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้าจอ "ดูข้อมูลในฐานข้อมูล" ใช้ดูว่าใน test.db มีข้อมูลอะไรบ้าง ครบทั้ง 4 ตาราง
//  (users, games, reviews, bookmarks) + ทดสอบ Login และ Hidden Gems
//  ไว้ดูตอนพัฒนาเท่านั้น ไม่ใช่หน้าจริงของแอป
//  ดูได้ใน Canvas ด้านขวาของ Xcode (Editor → Canvas)
//
//  ข้อมูลจริงเก็บอยู่ที่ไฟล์:
//      database/sqlite/test.db        ← ต้นฉบับ (เปิดดูใน DBeaver ได้)
//      IndieNest/Database/test.db     ← สำเนาที่ฝังไปกับแอป
//

import SwiftUI     // ชุดคำสั่งสร้างหน้าจอ
import GRDB        // ใช้ fetchAll ดึงข้อมูลทั้งตารางตรงๆ

struct DatabaseTestView: View {
    // @State = ตัวแปรของหน้าจอ ค่าเปลี่ยนเมื่อไหร่หน้าจอวาดใหม่เอง
    @State private var users: [User] = []                // ตาราง users
    @State private var latestGames: [GameSummary] = []   // ตาราง games (+ คะแนนเฉลี่ย)
    @State private var reviews: [Review] = []            // ตาราง reviews
    @State private var bookmarks: [Bookmark] = []        // ตาราง bookmarks
    @State private var hiddenGems: [GameSummary] = []    // ผลของ Hidden Gems
    @State private var loginMessage = ""                 // ผลการทดสอบ Login
    @State private var errorMessage = ""                 // ข้อความ error (ถ้ามี)

    var body: some View {
        NavigationStack {
            // List = รายการแบบเลื่อนได้ (เหมือนหน้า Settings ของ iPhone)
            List {
                // ---------- ผลทดสอบ Login ----------
                Section("ทดสอบ Login (player1 / test1234)") {
                    Text(loginMessage)
                }

                // ---------- ตาราง users ----------
                // \(...) = เอาค่าตัวแปรมาใส่ในข้อความ
                Section("ตาราง users (\(users.count) คน)") {
                    // ForEach = วนสร้างแถว 1 แถวต่อข้อมูล 1 ชิ้น
                    ForEach(users) { user in
                        HStack {
                            Text("#\(user.id ?? 0)")            // user_id
                                .foregroundStyle(.secondary)
                            Text(user.username).bold()          // ชื่อผู้ใช้
                            Text(user.email)                    // อีเมล
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(user.role)                     // player / developer
                                .font(.caption)
                                .foregroundStyle(user.role == "developer" ? .orange : .blue)
                        }
                    }
                }

                // ---------- ตาราง games ----------
                Section("ตาราง games (\(latestGames.count) เกม)") {
                    ForEach(latestGames) { game in
                        GameRow(game: game)
                    }
                }

                // ---------- ตาราง reviews ----------
                Section("ตาราง reviews (\(reviews.count) รีวิว)") {
                    ForEach(reviews) { review in
                        HStack {
                            // แสดงเป็น "เกม #1 โดย user #2"
                            Text("เกม #\(review.gameId) โดย user #\(review.userId)")
                                .font(.caption)
                            Spacer()
                            Text(String(repeating: "⭐️", count: review.rating))   // ดาวตามคะแนน
                                .font(.caption)
                            Text(review.comment ?? "")                             // ข้อความรีวิว
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // ---------- ตาราง bookmarks ----------
                Section("ตาราง bookmarks (\(bookmarks.count) รายการ)") {
                    ForEach(bookmarks) { bookmark in
                        Text("user #\(bookmark.userId) บันทึกเกม #\(bookmark.gameId)")
                            .font(.caption)
                    }
                }

                // ---------- Hidden Gems ----------
                Section("Hidden Gems (\(hiddenGems.count) เกม)") {
                    ForEach(hiddenGems) { game in
                        GameRow(game: game)
                    }
                }

                // ---------- error (โชว์เฉพาะตอนมี error) ----------
                if !errorMessage.isEmpty {
                    Section("Error") {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("ข้อมูลในฐานข้อมูล")    // ชื่อหน้าด้านบน
            .onAppear(perform: loadData)            // พอหน้าจอขึ้นมา → เรียก loadData()
        }
    }

    // ดึงข้อมูลจากฐานข้อมูลมาใส่ตัวแปร (หน้าจอจะอัปเดตเอง)
    func loadData() {
        let db = DatabaseManager.shared
        do {
            // ดึงทุกแถวของแต่ละตาราง (fetchAll = เอามาทั้งหมด)
            users = try db.dbQueue.read { try User.fetchAll($0) }
            reviews = try db.dbQueue.read { try Review.fetchAll($0) }
            bookmarks = try db.dbQueue.read { try Bookmark.fetchAll($0) }

            // ใช้ฟังก์ชันใน DatabaseManager
            latestGames = try db.fetchLatestGames()
            hiddenGems = try db.fetchHiddenGems()

            // ลองล็อกอินด้วยบัญชีทดสอบ
            if let user = try db.login(usernameOrEmail: "player1", password: "test1234") {
                loginMessage = "✅ เข้าสู่ระบบได้: \(user.username) (\(user.role))"
            } else {
                loginMessage = "❌ เข้าสู่ระบบไม่ได้"
            }
        } catch {
            errorMessage = error.localizedDescription   // เกิด error → เก็บข้อความไว้โชว์
        }
    }
}

// หน้าตาแถว 1 แถว = เกม 1 เกม
// private = ใช้ได้เฉพาะในไฟล์นี้
private struct GameRow: View {
    let game: GameSummary       // เกมที่จะแสดง (ส่งมาจากข้างบน)

    var body: some View {
        // VStack(alignment: .leading) = เรียงบนลงล่าง ชิดซ้าย
        VStack(alignment: .leading, spacing: 4) {
            Text("#\(game.id) \(game.title)").font(.headline)       // เลขเกม + ชื่อเกม
            Text("\(game.genre) • โดย \(game.developerName)")       // ประเภท + คนทำ
                .font(.subheadline)
                .foregroundStyle(.secondary)                        // สีเทา
            Text("⭐️ \(game.ratingText)  (\(game.reviewCount) รีวิว)") // คะแนน + จำนวนรีวิว
                .font(.caption)
        }
    }
}

// ตัวอย่างใน Canvas
#Preview {
    DatabaseTestView()
}
