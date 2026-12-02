//
//  DatabaseTestView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้าจอ "ทดสอบฐานข้อมูล" ใช้ดูว่าดึงข้อมูลจาก test.db ได้จริงไหม
//  ไว้ดูตอนพัฒนาเท่านั้น ไม่ใช่หน้าจริงของแอป
//  ดูได้ใน Canvas ด้านขวาของ Xcode (Editor → Canvas)
//

import SwiftUI

struct DatabaseTestView: View {
    // @State = ตัวแปรของหน้าจอ ค่าเปลี่ยนเมื่อไหร่หน้าจอวาดใหม่เอง
    @State private var latestGames: [GameSummary] = []   // รายการเกมล่าสุด (เริ่มต้นว่าง)
    @State private var hiddenGems: [GameSummary] = []    // รายการ Hidden Gems
    @State private var loginMessage = ""                 // ผลการทดสอบ Login
    @State private var errorMessage = ""                 // ข้อความ error (ถ้ามี)

    var body: some View {
        NavigationStack {
            // List = รายการแบบเลื่อนได้ (เหมือนหน้า Settings ของ iPhone)
            List {
                // กล่อง 1: ผลทดสอบ Login
                Section("ทดสอบ Login (player1 / test1234)") {
                    Text(loginMessage)
                }

                // กล่อง 2: เกมล่าสุด  (\(...) = เอาค่าตัวแปรมาใส่ในข้อความ)
                Section("Home Feed – เกมล่าสุด (\(latestGames.count) เกม)") {
                    // ForEach = วนสร้างแถว 1 แถวต่อ 1 เกม
                    ForEach(latestGames) { game in
                        GameRow(game: game)
                    }
                }

                // กล่อง 3: Hidden Gems
                Section("Hidden Gems (\(hiddenGems.count) เกม)") {
                    ForEach(hiddenGems) { game in
                        GameRow(game: game)
                    }
                }

                // กล่อง 4: error (โชว์เฉพาะตอนมี error)
                if !errorMessage.isEmpty {
                    Section("Error") {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("ทดสอบฐานข้อมูล")     // ชื่อหน้าด้านบน
            .onAppear(perform: loadData)            // พอหน้าจอขึ้นมา → เรียก loadData()
        }
    }

    // ดึงข้อมูลจาก DatabaseManager มาใส่ตัวแปร (หน้าจอจะอัปเดตเอง)
    func loadData() {
        do {
            latestGames = try DatabaseManager.shared.fetchLatestGames()   // ดึงเกมล่าสุด
            hiddenGems = try DatabaseManager.shared.fetchHiddenGems()     // ดึง Hidden Gems

            // ลองล็อกอินด้วยบัญชีทดสอบ
            if let user = try DatabaseManager.shared.login(usernameOrEmail: "player1", password: "test1234") {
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
            Text(game.title).font(.headline)                        // ชื่อเกม ตัวหนา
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
