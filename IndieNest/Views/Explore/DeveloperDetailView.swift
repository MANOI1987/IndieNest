//
//  DeveloperDetailView.swift
//  IndieNest
//
//  หน้ารายละเอียดของ Developer:
//  แสดงข้อมูลสรุปของ Dev คนนี้ และรายการเกมทั้งหมดที่โพสต์ไว้
//  (ใช้ NavigationStack ของแท็บ Explore ที่เปิดมา ไม่ต้องครอบซ้ำ)
//

import SwiftUI

struct DeveloperDetailView: View {

    // ข้อมูล Developer ที่ส่งมาจากการ์ดในหน้า Explore
    let developer: DeveloperSummary

    // รายการเกมทั้งหมดของ Developer คนนี้ (โหลดจากฐานข้อมูลตอนเปิดหน้า)
    @State private var games: [GameSummary] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // MARK: - การ์ดข้อมูลสรุปของ Developer
                headerCard

                // MARK: - รายการผลงานเกม
                Text("ผลงานเกม (\(games.count))")
                    .font(.title3)
                    .bold()

                if games.isEmpty {
                    ContentUnavailableView("ยังไม่มีเกมที่โพสต์", systemImage: "gamecontroller")
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(games) { game in
                            // กดที่การ์ดเกมเพื่อไปหน้ารายละเอียดเกมนั้น
                            NavigationLink {
                                GameDetailView(gameId: game.id)
                            } label: {
                                // ซ่อนชื่อคนทำในการ์ดเกม เพราะหน้านี้อยู่ในหน้าของ Dev คนนี้อยู่แล้ว
                                GameCardView(game: game, showsDeveloper: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .background(AppTheme.surface)
        .navigationTitle(developer.username)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadGames)
    }

    // MARK: - การ์ดส่วนหัวของ Developer

    private var headerCard: some View {
        HStack(spacing: 16) {
            // วงกลมตัวอักษรแรกของชื่อ Dev
            Text(developer.firstLetter)
                .font(.title)
                .bold()
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(AppTheme.accent)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(developer.username)
                    .font(.title2)
                    .bold()

                Text("Developer")
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppTheme.primary.opacity(0.14))
                    .foregroundStyle(AppTheme.primary)
                    .clipShape(Capsule())

                // สถิติรวม: จำนวนเกม + ดาวคะแนนเฉลี่ย + จำนวนรีวิว
                HStack(spacing: 12) {
                    Text("\(developer.gameCount) เกม")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(AppTheme.accent)

                        Text(developer.ratingText)
                            .font(.subheadline)

                        Text("(\(developer.reviewCount) รีวิว)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    // ดึงเกมทั้งหมดของ Developer คนนี้จาก DatabaseManager
    private func loadGames() {
        games = (try? DatabaseManager.shared.fetchGames(developerId: developer.id)) ?? []
    }
}

#Preview {
    NavigationStack {
        DeveloperDetailView(
            developer: DeveloperSummary(
                id: 7,
                username: "dev1",
                gameCount: 2,
                averageRating: 4.5,
                reviewCount: 8
            )
        )
    }
    .environment(previewAuth("player1"))
}
