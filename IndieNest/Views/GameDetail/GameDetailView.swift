//
//  GameDetailView.swift
//  IndieNest
//
//  หน้ารายละเอียดเกม: รูปปก, ชื่อ, ประเภท, คนทำ, คะแนน,
//  ปุ่มเปิด itch.io, ปุ่ม Bookmark (มุมขวาบน) และส่วนรีวิว
//  วิธีใช้:  NavigationLink { GameDetailView(gameId: game.id) } label: { GameCardView(game: game) }
//  (ไม่มี NavigationStack ของตัวเอง → ใช้ของแท็บที่เปิดมา)
//

import SwiftUI

struct GameDetailView: View {

    @Environment(AuthManager.self) private var auth
    @Environment(\.openURL) private var openURL       // ใช้เปิดลิงก์ YouTube / เว็บ

    let gameId: Int64

    @State private var game: GameSummary?
    @State private var isBookmarked = false
    @State private var errorMessage = ""

    var body: some View {
        ScrollView {
            if let game {
                VStack(alignment: .leading, spacing: 16) {

                    // MARK: - รูปปก
                    AsyncImage(url: URL(string: game.coverURL ?? "")) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            ZStack {
                                Color.gray.opacity(0.15)
                                Image(systemName: "gamecontroller.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // MARK: - ข้อมูลเกม
                    VStack(alignment: .leading, spacing: 6) {
                        Text(game.title)
                            .font(.title)
                            .bold()
                        Text("\(game.genre) • โดย \(game.developerName)")
                            .foregroundStyle(.secondary)
                        HStack(spacing: 8) {
                            StarRatingView(rating: .constant(fullStars(of: game)),
                                           isEditable: false, size: 16)
                            Text("\(game.ratingText) (\(game.reviewCount) รีวิว)")
                                .foregroundStyle(.secondary)
                        }
                    }

                    // MARK: - ปุ่มเปิด itch.io
                    if let url = itchLink(of: game) {
                        Link(destination: url) {
                            Label("เปิดเกมใน itch.io", systemImage: "arrow.up.right.square")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppTheme.accent)        // ปุ่มเด่น (CTA)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // MARK: - ตัวอย่างเกม (โชว์เฉพาะเกมที่มีลิงก์ trailer)
                    if let trailer = game.trailerURL?.trimmingCharacters(in: .whitespaces),
                       !trailer.isEmpty, let trailerLink = URL(string: trailer) {
                        trailerSection(link: trailer, url: trailerLink)
                    }

                    Divider()

                    // MARK: - รีวิว
                    ReviewSection(gameId: gameId, onSaved: loadGame)
                }
                .padding()
            } else if !errorMessage.isEmpty {
                Text(errorMessage).foregroundStyle(.red).padding()
            } else {
                ProgressView().padding(.top, 80)
            }
        }
        .navigationTitle(game?.title ?? "")
        .navigationBarTitleDisplayMode(.inline)
        // MARK: - ปุ่ม Bookmark มุมขวาบน (เฉพาะคนที่ล็อกอิน)
        .toolbar {
            if auth.currentUser != nil {
                Button(action: toggleBookmark) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(AppTheme.coral)
                }
                .accessibilityLabel(isBookmarked ? "เอาออกจากที่บันทึกไว้" : "บันทึกเกมนี้")
            }
        }
        .onAppear(perform: loadGame)
    }

    // จำนวนดาวเต็มดวงที่วาด (ปัดลง เช่น 4.5 → 4 ดวง ส่วนตัวเลขข้างๆ ยังโชว์ 4.5)
    func fullStars(of game: GameSummary) -> Int {
        Int((game.averageRating ?? 0).rounded(.down))
    }

    // ลิงก์ itch.io ที่เปิดได้จริงเท่านั้น (ต้องขึ้นต้น http/https) → ไม่ผ่าน = ไม่โชว์ปุ่ม
    // ส่วนตัวอย่างเกม: ลิงก์ YouTube → การ์ดรูปปกวิดีโอ 16:9 + ปุ่ม Play
    //                 ลิงก์อื่น   → ปุ่ม Watch Trailer ธรรมดา
    @ViewBuilder
    func trailerSection(link: String, url: URL) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ตัวอย่างเกม")
                .font(.title3)
                .bold()

            if let thumbnail = YouTubeLink.thumbnailURL(for: link) {
                Button { openURL(url) } label: {
                    AsyncImage(url: thumbnail) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFill()
                        } else {
                            AppTheme.primary.opacity(0.2)
                        }
                    }
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .overlay {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.white, AppTheme.coral)
                            .shadow(radius: 4)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("เล่นตัวอย่างเกมบน YouTube")
            } else {
                Button { openURL(url) } label: {
                    Label("Watch Trailer", systemImage: "play.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
            }
        }
    }

    func itchLink(of game: GameSummary) -> URL? {
        guard let url = URL(string: game.itchURL.trimmingCharacters(in: .whitespaces)),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else { return nil }
        return url
    }

    // โหลดข้อมูลเกม + สถานะ Bookmark (เรียกซ้ำหลังบันทึกรีวิว เพื่ออัปเดตคะแนนเฉลี่ย)
    func loadGame() {
        do {
            game = try DatabaseManager.shared.fetchGame(id: gameId)
            if game == nil { errorMessage = "ไม่พบเกมนี้" }
            if let userId = auth.currentUser?.id {
                isBookmarked = try DatabaseManager.shared.isBookmarked(userId: userId, gameId: gameId)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleBookmark() {
        guard let userId = auth.currentUser?.id else { return }
        do {
            isBookmarked = try DatabaseManager.shared.toggleBookmark(userId: userId, gameId: gameId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("Horror Game (player1 เคยรีวิวแล้ว)") {
    NavigationStack { GameDetailView(gameId: 1) }
        .environment(previewAuth("player1"))
}

#Preview("Action Game (ยังไม่มีรีวิว)") {
    NavigationStack { GameDetailView(gameId: 4) }
        .environment(previewAuth("player1"))
}
