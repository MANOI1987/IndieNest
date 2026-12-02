//
//  MyGamesView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้า "เกมของฉัน" (My Games) — เฉพาะ Developer (Issue #3)
//    - ดูรายการเกมที่ตัวเองโพสต์
//    - กดปุ่ม + มุมขวาบน → เปิดฟอร์มโพสต์เกมใหม่ (CreateGameView)
//    - ปัดแถวไปทางซ้าย → ลบเกม (ถามยืนยันก่อน)
//

import SwiftUI

struct MyGamesView: View {
    @Environment(AuthManager.self) private var auth

    @State private var games: [GameSummary] = []      // เกมของ developer คนนี้
    @State private var showCreateForm = false         // true = เปิดฟอร์มโพสต์เกม
    @State private var gameToDelete: GameSummary?     // เกมที่กำลังจะลบ (nil = ไม่ได้ลบอะไร)
    @State private var errorMessage = ""

    var body: some View {
        List {
            // ---------- ยังไม่มีเกม ----------
            if games.isEmpty {
                // ContentUnavailableView = หน้าว่างสำเร็จรูปของ iOS (ไอคอน + ข้อความ)
                ContentUnavailableView {
                    Label("ยังไม่มีเกม", systemImage: "gamecontroller")
                } description: {
                    Text("กดปุ่ม + มุมขวาบน เพื่อโพสต์เกมแรกของคุณจาก itch.io")
                }
            }

            // ---------- รายการเกม ----------
            ForEach(games) { game in
                MyGameRow(game: game)
                    // ปัดซ้ายแล้วมีปุ่ม "ลบ"
                    .swipeActions {
                        Button("ลบ", role: .destructive) {
                            gameToDelete = game     // จำไว้ก่อน แล้วถามยืนยัน
                        }
                    }
            }

            // ---------- error ----------
            if !errorMessage.isEmpty {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .navigationTitle("เกมของฉัน")
        // ปุ่ม + มุมขวาบน
        .toolbar {
            Button {
                showCreateForm = true
            } label: {
                Label("โพสต์เกม", systemImage: "plus")
            }
        }
        .onAppear(perform: loadGames)       // เปิดหน้า → โหลดเกม
        // sheet = หน้าที่เลื่อนขึ้นมาจากด้านล่าง
        .sheet(isPresented: $showCreateForm) {
            // onSaved = สิ่งที่ทำหลังบันทึกเกมเสร็จ → โหลดรายการใหม่
            CreateGameView(onSaved: loadGames)
        }
        // ถามยืนยันก่อนลบ
        .confirmationDialog("ลบเกม \"\(gameToDelete?.title ?? "")\" ใช่ไหม?",
                            isPresented: Binding(get: { gameToDelete != nil },
                                                 set: { if !$0 { gameToDelete = nil } }),
                            titleVisibility: .visible) {
            Button("ลบเกม", role: .destructive) {
                if let game = gameToDelete {
                    deleteGame(game)
                }
            }
            Button("ยกเลิก", role: .cancel) {}
        } message: {
            Text("รีวิวและบุ๊กมาร์กของเกมนี้จะถูกลบด้วย และกู้คืนไม่ได้")
        }
    }

    // ดึงเกมของ developer คนนี้จากฐานข้อมูล
    func loadGames() {
        guard let userId = auth.currentUser?.id else { return }
        do {
            games = try DatabaseManager.shared.fetchGames(developerId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // ลบเกม แล้วโหลดรายการใหม่
    func deleteGame(_ game: GameSummary) {
        do {
            try DatabaseManager.shared.deleteGame(id: game.id)
            gameToDelete = nil
            loadGames()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// แถวแสดงเกม 1 เกม (ชั่วคราว: พอโดจิทำ GameCardView เสร็จ ให้เปลี่ยนมาใช้ GameCardView แทน)
struct MyGameRow: View {
    let game: GameSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(game.title)
                .font(.headline)
            Text(game.genre)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("⭐️ \(game.ratingText)  (\(game.reviewCount) รีวิว)")
                .font(.caption)
        }
        .padding(.vertical, 4)
    }
}

// ตัวอย่างใน Canvas (ล็อกอินเป็น dev1 ซึ่งมี 2 เกม)
#Preview {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "dev1", password: "test1234")
    return NavigationStack {
        MyGamesView()
    }
    .environment(auth)
}
