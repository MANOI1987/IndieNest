//
//  DeveloperCardView.swift
//  IndieNest
//
//  การ์ด Developer สำหรับแสดงในหน้า Explore (โหมด Developers)
//  โครงสร้างคล้าย GameCardView เพื่อให้หน้าตาเข้ากับทั้งแอปและเข้าใจง่าย
//  วิธีใช้: DeveloperCardView(developer: dev)
//

import SwiftUI

struct DeveloperCardView: View {

    // รับข้อมูลสรุปของ Developer จากหน้า Explore
    let developer: DeveloperSummary

    var body: some View {
        HStack(spacing: 14) {

            // MARK: - รูปโปรไฟล์ตัวอักษรแรก (สีส้มสำหรับ Developer เหมือนหน้า ProfileView)
            Text(developer.firstLetter)
                .font(.title2)
                .bold()
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(AppTheme.accent)
                .clipShape(Circle())

            // MARK: - ชื่อและสถิติของ Developer
            VStack(alignment: .leading, spacing: 6) {

                // แถวบน: ชื่อ Dev + ป้าย Developer
                HStack(spacing: 8) {
                    Text(developer.username)
                        .font(.headline)
                        .fontWeight(.bold)
                        .lineLimit(1)

                    Text("Developer")
                        .font(.caption2)
                        .bold()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(AppTheme.primary.opacity(0.14))
                        .foregroundStyle(AppTheme.primary)
                        .clipShape(Capsule())
                }

                // แถวล่าง: จำนวนเกม + คะแนนเฉลี่ยและจำนวนรีวิว
                HStack(spacing: 12) {
                    Label("\(developer.gameCount) เกม", systemImage: "gamecontroller.fill")
                        .font(.caption)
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

            Spacer(minLength: 0)

            // ลูกศรบอกว่ากดเข้าไปดูผลงานเกมของ Dev คนนี้ได้
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()                                                                   // พื้นการ์ด + มุมมน 14 + เงา
        .contentShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))     // กดได้ทั้งการ์ด
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 12) {
        DeveloperCardView(
            developer: DeveloperSummary(
                id: 7,
                username: "dev1",
                gameCount: 2,
                averageRating: 4.5,
                reviewCount: 8
            )
        )
        DeveloperCardView(
            developer: DeveloperSummary(
                id: 9,
                username: "new_studio",
                gameCount: 0,
                averageRating: nil,
                reviewCount: 0
            )
        )
        Spacer()
    }
    .padding()
    .background(AppTheme.surface)
}
