//
//  MyGamesView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้า "เกมของฉัน" (My Games) — เฉพาะ Developer (Issue #3)
//    - ดูรายการเกมที่ตัวเองโพสต์
//    - กดปุ่ม + มุมขวาบน → เปิดฟอร์มโพสต์เกมใหม่ (CreateGameView)
//    - กดปุ่มดินสอ → แก้ไขเกม (EditGameView)
//    - ปัดแถวไปทางซ้าย → ลบเกม (ถามยืนยันก่อน)
//

import SwiftUI

struct MyGamesView: View {
    @Environment(AuthManager.self) private var auth

    @State private var games: [GameSummary] = []      // เกมของ developer คนนี้
    @State private var showCreateForm = false         // true = เปิดฟอร์มโพสต์เกม
    @State private var gameToDelete: GameSummary?     // เกมที่กำลังจะลบ (nil = ไม่ได้ลบอะไร)
    @State private var gameToEdit: GameSummary?       // ไม่ nil = เปิดฟอร์มแก้ไขเกม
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
                HStack(spacing: 8) {
                    GameCardView(game: game, showsDeveloper: false)   // หน้านี้เป็นเกมของเราเอง ไม่ต้องโชว์ชื่อคนทำ
                        // กดการ์ด → หน้ารายละเอียดเกม (ลิงก์ซ่อนไว้ด้านหลัง จะได้ไม่มีลูกศร > ในแถว)
                        .background(NavigationLink("", destination: GameDetailView(gameId: game.id)).opacity(0))

                    // ปุ่มแก้ไข (.borderless = กดปุ่มแล้วไม่ไปเปิดหน้ารายละเอียด)
                    Button {
                        gameToEdit = game
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.primary)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("แก้ไข \(game.title)")
                }
                    .listRowSeparator(.hidden)          // ไม่ต้องมีเส้นคั่น เพราะการ์ดมีกรอบอยู่แล้ว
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
        .listStyle(.plain)                  // แบบเรียบ ให้การ์ดเต็มความกว้าง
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
        .sheet(item: $gameToEdit) { game in
            EditGameView(game: game, onSaved: loadGames)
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
            // ส่ง id ของคนที่ล็อกอินไปด้วย → ฐานข้อมูลยอมให้ลบเฉพาะเกมของตัวเอง
            try DatabaseManager.shared.deleteGame(id: game.id, ownerId: auth.currentUser?.id ?? -1)
            gameToDelete = nil
            loadGames()
        } catch {
            errorMessage = error.localizedDescription
        }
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
