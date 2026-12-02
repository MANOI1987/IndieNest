//
//  DatabaseTestView.swift
//  IndieNest
//
//  หน้าจอสำหรับเช็กว่าฐานข้อมูลทำงาน (ไว้ดูตอนพัฒนาเท่านั้น ไม่ใช่หน้าจริงของแอป)
//  ดูได้ใน Canvas ด้านขวาของ Xcode (Editor → Canvas หรือกด ⌥⌘↩)
//

import SwiftUI

struct DatabaseTestView: View {
    @State private var latestGames: [GameSummary] = []
    @State private var hiddenGems: [GameSummary] = []
    @State private var loginMessage = ""
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section("ทดสอบ Login (player1 / test1234)") {
                    Text(loginMessage)
                }

                Section("Home Feed – เกมล่าสุด (\(latestGames.count) เกม)") {
                    ForEach(latestGames) { game in
                        GameRow(game: game)
                    }
                }

                Section("Hidden Gems (\(hiddenGems.count) เกม)") {
                    ForEach(hiddenGems) { game in
                        GameRow(game: game)
                    }
                }

                if !errorMessage.isEmpty {
                    Section("Error") {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("ทดสอบฐานข้อมูล")
            .onAppear(perform: loadData)
        }
    }

    // ดึงข้อมูลจาก DatabaseManager มาแสดง
    func loadData() {
        do {
            latestGames = try DatabaseManager.shared.fetchLatestGames()
            hiddenGems = try DatabaseManager.shared.fetchHiddenGems()

            if let user = try DatabaseManager.shared.login(usernameOrEmail: "player1", password: "test1234") {
                loginMessage = "✅ เข้าสู่ระบบได้: \(user.username) (\(user.role))"
            } else {
                loginMessage = "❌ เข้าสู่ระบบไม่ได้"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// แถวแสดงเกม 1 เกม
private struct GameRow: View {
    let game: GameSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(game.title).font(.headline)
            Text("\(game.genre) • โดย \(game.developerName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("⭐️ \(game.ratingText)  (\(game.reviewCount) รีวิว)")
                .font(.caption)
        }
    }
}

#Preview {
    DatabaseTestView()
}
