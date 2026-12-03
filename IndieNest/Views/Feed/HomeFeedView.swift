//
//  HomeFeedView.swift
//  IndieNest
//
//  Created by kanisorn on 3/12/2569 BE.
//

import Foundation

import SwiftUI

struct HomeFeedView: View {

    // MARK: - Variables

    @State private var games: [GameSummary] = []
    @State private var errorMessage = ""
    @State private var isLoading = false

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 16) {

                // หัวข้อหน้า Home
                VStack(alignment: .leading, spacing: 5) {

                    Text("Discover Indie Games")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Find your next favorite game.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // แสดงจำนวนเกม
                Text("Latest Games (\(games.count))")
                    .font(.headline)

                // แสดงสถานะ Loading
                if isLoading {

                    ProgressView("Loading games...")
                        .frame(maxWidth: .infinity)
                        .padding()

                } else if !errorMessage.isEmpty {

                    // แสดง Error
                    VStack(spacing: 10) {

                        Text(errorMessage)
                            .foregroundStyle(.red)

                        Button("Try Again") {
                            loadGames()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()

                } else if games.isEmpty {

                    // กรณีไม่มีเกม
                    ContentUnavailableView(
                        "No Games Yet",
                        systemImage: "gamecontroller",
                        description: Text("There are no games available.")
                    )

                } else {

                    // แสดง Game Cards
                    LazyVStack(spacing: 12) {

                        ForEach(games) { game in

                            // กดการ์ด → เปิดหน้ารายละเอียดเกม
                            NavigationLink {
                                GameDetailView(gameId: game.id)
                            } label: {
                                GameCardView(game: game)
                            }
                            .buttonStyle(.plain)    // ไม่ให้ตัวหนังสือในการ์ดกลายเป็นสีฟ้า

                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemBackground))
        .refreshable {
            loadGames()
        }
        // ทุกครั้งที่กลับมาหน้านี้ → โหลดใหม่ (เกมที่เพิ่งโพสต์จะขึ้นทันที)
        .onAppear {
            loadGames()
        }
    }

    // MARK: - Load Games

    func loadGames() {

        isLoading = true
        errorMessage = ""

        do {

            // ดึงเกมจาก Database
            games = try DatabaseManager.shared.fetchLatestGames()

        } catch {

            errorMessage = error.localizedDescription

        }

        isLoading = false
    }
}


#Preview {
    NavigationStack {
        HomeFeedView()
    }
    .environment(previewAuth("player1"))   // หน้า Game Details ต้องรู้ว่าใครล็อกอิน
}
