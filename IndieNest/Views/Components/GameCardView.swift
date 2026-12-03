//
//  GameCardView.swift
//  IndieNest
//
//  Created by kanisorn on 2/12/2569 BE.
//
//  การ์ดเกมกลาง ใช้ได้ทุกหน้า (Home, Explore, Hidden Gems, Bookmarks, My Games)
//  วิธีใช้:  GameCardView(game: summary)
//           GameCardView(game: summary, showsDeveloper: false)   // ซ่อนชื่อคนทำ (เช่น หน้า My Games)
//

import SwiftUI

struct GameCardView: View {

    // รับข้อมูลเกมจากหน้าที่เรียกใช้งาน
    let game: GameSummary

    // แสดงชื่อ developer ไหม (ค่าเริ่มต้น = แสดง)
    var showsDeveloper: Bool = true

    var body: some View {

        HStack(spacing: 12) {

            // MARK: - รูปปกเกม

            AsyncImage(url: URL(string: game.coverURL ?? "")) { phase in

                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    // ไม่มีรูป / โหลดไม่สำเร็จ → ไอคอนจอยเกม
                    ZStack {
                        Color.gray.opacity(0.15)

                        Image(systemName: "gamecontroller.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 105, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            // MARK: - ข้อมูลเกม

            VStack(alignment: .leading, spacing: 7) {

                // ชื่อเกม
                Text(game.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)

                // ประเภทเกม (ป้ายสีตามประเภท จาก AppTheme)
                Text(game.genre)
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppTheme.genreTagColors(for: game.genre).background)
                    .foregroundStyle(AppTheme.genreTagColors(for: game.genre).foreground)
                    .clipShape(Capsule())

                // Developer
                if showsDeveloper {
                    Text("โดย \(game.developerName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                // คะแนนและจำนวนรีวิว
                HStack(spacing: 5) {

                    Image(systemName: "star.fill")
                        .foregroundStyle(AppTheme.accent)

                    Text(game.ratingText)
                        .font(.subheadline)

                    Text("(\(game.reviewCount) รีวิว)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 120, alignment: .center)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()                                                       // พื้นการ์ด + มุมมน 14 + เงา (AppTheme)
        .contentShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))     // กดได้ทั้งการ์ด (ใช้กับ NavigationLink)
        // VoiceOver อ่านทั้งการ์ดเป็นประโยคเดียว
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        GameCardView(
            game: GameSummary(
                id: 1,
                userId: 7,
                title: "Horror Game",
                genre: "Horror",
                coverURL: nil,
                itchURL: "https://example.com",
                developerName: "dev1",
                averageRating: 4.5,
                reviewCount: 6
            )
        )

        Spacer()
    }
    .padding()
}
