//
//  BookmarksView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้า "เกมที่บันทึกไว้" (Bookmarks / Saved Games List) — Issue #4
//    - ดูรายการเกมที่ผู้ใช้กดบันทึกไว้ (บันทึกล่าสุดอยู่บน)
//    - เอาออกได้ 2 วิธี: กดปุ่ม 🔖 มุมขวาบนของการ์ด หรือปัดการ์ดไปทางซ้าย
//    - ยังไม่ได้บันทึกเกมไหน → โชว์หน้าว่างพร้อมคำแนะนำ
//
//  ใช้ได้ทั้ง Player และ Developer
//  หน้านี้ไม่มี NavigationStack ของตัวเอง → คนที่เปิดหน้านี้ (แท็บ/หน้า Profile) เป็นคนใส่ให้
//

import SwiftUI

struct BookmarksView: View {
    @Environment(AuthManager.self) private var auth

    @State private var games: [GameSummary] = []    // เกมที่บันทึกไว้
    @State private var errorMessage = ""

    var body: some View {
        List {
            // ---------- ยังไม่มีเกมที่บันทึก ----------
            if games.isEmpty {
                ContentUnavailableView {
                    Label("ยังไม่มีเกมที่บันทึกไว้", systemImage: "bookmark")
                } description: {
                    Text("กดปุ่ม 🔖 ในหน้ารายละเอียดเกม เพื่อเก็บเกมที่สนใจไว้ดูทีหลัง")
                }
            }

            // ---------- รายการเกม ----------
            ForEach(games) { game in
                GameCardView(game: game)                // การ์ดเกมของโดจิ (ใช้แบบเดียวกันทั้งแอป)
                    // กดการ์ด → หน้ารายละเอียดเกม (ลิงก์ซ่อนไว้ด้านหลัง จะได้ไม่มีลูกศร > ในแถว)
                    .background(NavigationLink("", destination: GameDetailView(gameId: game.id)).opacity(0))
                    // วางปุ่มเอาออกไว้มุมขวาบนของการ์ด
                    .overlay(alignment: .topTrailing) {
                        Button {
                            remove(game)
                        } label: {
                            Image(systemName: "bookmark.slash.fill")
                                .foregroundStyle(AppTheme.coral)
                                .padding(10)
                        }
                        .buttonStyle(.borderless)       // ให้กดได้เฉพาะไอคอน ไม่ใช่ทั้งการ์ด
                        .accessibilityLabel("เอาออกจากที่บันทึกไว้")
                    }
                    .listRowSeparator(.hidden)          // ไม่ต้องมีเส้นคั่น เพราะการ์ดมีกรอบอยู่แล้ว
                // ปัดซ้ายแล้วมีปุ่ม "เอาออก"
                .swipeActions {
                    Button("เอาออก", role: .destructive) {
                        remove(game)
                    }
                }
            }

            // ---------- error ----------
            if !errorMessage.isEmpty {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .listStyle(.plain)                  // แบบเรียบ ให้การ์ดเต็มความกว้าง
        .navigationTitle("เกมที่บันทึกไว้")
        .onAppear(perform: loadGames)       // เปิดหน้า → โหลดรายการ
        .refreshable { loadGames() }        // ดึงหน้าจอลง → โหลดใหม่
    }

    // ดึงเกมที่บันทึกไว้ของคนที่ล็อกอินอยู่
    func loadGames() {
        guard let userId = auth.currentUser?.id else { return }
        do {
            games = try DatabaseManager.shared.fetchBookmarkedGames(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // เอาเกมออกจากที่บันทึกไว้ แล้วโหลดรายการใหม่
    func remove(_ game: GameSummary) {
        guard let userId = auth.currentUser?.id else { return }
        do {
            try DatabaseManager.shared.removeBookmark(userId: userId, gameId: game.id)
            loadGames()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// ---------- ตัวอย่างใน Canvas ----------
#Preview("player1 (บันทึก 2 เกม)") {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "player1", password: "test1234")
    return NavigationStack { BookmarksView() }.environment(auth)
}

#Preview("player3 (ยังไม่บันทึก)") {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "player3", password: "test1234")
    return NavigationStack { BookmarksView() }.environment(auth)
}
