//
//  GameCardView.swift
//  IndieNest
//
//  Created by kanisorn on 2/12/2569 BE.
//

import Foundation

import SwiftUI

struct GameCardView: View {

    // รับข้อมูลเกมจากหน้าที่เรียกใช้งาน
    let game: GameSummary

    var body: some View {

        HStack(spacing: 12) {

            // MARK: - รูปปกเกม

            AsyncImage(url: URL(string: game.coverURL ?? "")) { phase in

                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()

                } else {
                    ZStack {
                        Color.gray.opacity(0.15)

                        Image(systemName: "gamecontroller.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 105, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 12))


            // MARK: - ข้อมูลเกม

            
            VStack(alignment: .leading, spacing: 7) {

                // ชื่อเกม
                Text(game.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)

                // ประเภทเกม
                Text(game.genre)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Developer
                Text("โดย \(game.developerName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // คะแนนและจำนวนรีวิว
                HStack(spacing: 5) {

                    Image(systemName: "star.fill")
                        .foregroundStyle(.orange)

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
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
