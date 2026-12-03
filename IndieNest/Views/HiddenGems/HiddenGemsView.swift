//
//  HiddenGemsView.swift
//  IndieNest
//
//  หน้า Hidden Gems: เกมดีที่ยังไม่ค่อยมีคนรู้จัก
//  เงื่อนไข (อยู่ใน DatabaseManager.fetchHiddenGems):
//      มีรีวิว 1-5 รีวิว (ยังไม่ดัง)  และ  คะแนนเฉลี่ย ≥ 4.0 (แต่ดี)
//

import SwiftUI

struct HiddenGemsView: View {

    @State private var games: [GameSummary] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("เกมคะแนนดี (≥ 4.0) ที่มีรีวิวไม่เกิน 5 รีวิว")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if games.isEmpty {
                    ContentUnavailableView("ยังไม่มี Hidden Gems",
                                           systemImage: "diamond",
                                           description: Text("ลองรีวิวเกมที่ชอบ เพื่อช่วยให้เกมดีๆ ถูกค้นพบ"))
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(games) { game in
                            NavigationLink {
                                GameDetailView(gameId: game.id)
                            } label: {
                                GameCardView(game: game)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .background(AppTheme.surface)
        .navigationTitle("Hidden Gems")
        // กลับมาหน้านี้ทุกครั้ง → โหลดใหม่ (คะแนนอาจเปลี่ยนหลังมีคนรีวิว)
        .onAppear { games = (try? DatabaseManager.shared.fetchHiddenGems()) ?? [] }
    }
}

#Preview {
    NavigationStack { HiddenGemsView() }
        .environment(previewAuth("player1"))
}
