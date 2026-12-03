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

    let gameId: Int64

    @State private var game: GameSummary?
    @State private var isBookmarked = false
    @State private var errorMessage = ""
    @State private var showEditForm = false          // true = เปิดฟอร์มแก้ไขเกม
    @State private var safariPage: SafariPage?       // ไม่ nil = กำลังเปิด Safari sheet ในแอป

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
                    if let trailer = game.trailerURL, let trailerLink = YouTubeLink.webURL(from: trailer) {
                        trailerSection(url: trailerLink)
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
            // ปุ่มแก้ไข: เฉพาะ Developer ที่เป็นเจ้าของเกมนี้
            if canEdit {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditForm = true
                    } label: {
                        Image(systemName: "pencil")
                            .foregroundStyle(AppTheme.primary)
                    }
                    .accessibilityLabel("แก้ไขเกมนี้")
                }
            }
            if auth.currentUser != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: toggleBookmark) {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(AppTheme.coral)
                    }
                    .accessibilityLabel(isBookmarked ? "เอาออกจากที่บันทึกไว้" : "บันทึกเกมนี้")
                }
            }
        }
        .sheet(isPresented: $showEditForm) {
            if let game {
                EditGameView(game: game, onSaved: loadGame)
            }
        }
        .sheet(item: $safariPage) { page in
            SafariView(url: page.url).ignoresSafeArea()
        }
        .onAppear(perform: loadGame)
    }

    // คนที่ล็อกอินเป็น Developer และเป็นเจ้าของเกมนี้หรือไม่
    var canEdit: Bool {
        guard let user = auth.currentUser, let game else { return false }
        return user.role == "developer" && user.id == game.userId
    }

    // จำนวนดาวเต็มดวงที่วาด (ปัดลง เช่น 4.5 → 4 ดวง ส่วนตัวเลขข้างๆ ยังโชว์ 4.5)
    func fullStars(of game: GameSummary) -> Int {
        Int((game.averageRating ?? 0).rounded(.down))
    }

    // ส่วนตัวอย่างเกม: ลิงก์ YouTube → เล่นในหน้านี้ได้เลย (16:9) + ปุ่มเปิดเต็มจอ
    //                 ลิงก์อื่น   → การ์ดปุ่มเปิด Safari ในแอป
    @ViewBuilder
    func trailerSection(url: URL) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ตัวอย่างเกม")
                .font(.title3)
                .bold()

            if let videoID = YouTubeLink.videoID(from: url.absoluteString) {
                YouTubePlayerView(videoID: videoID)
                    .id(videoID)            // แก้ลิงก์ trailer แล้ว → สร้างตัวเล่นใหม่
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                // เผื่อเจ้าของคลิปไม่ให้ embed
                Button {
                    safariPage = SafariPage(url: YouTubeLink.watchURL(videoID: videoID) ?? url)
                } label: {
                    Label("เปิดแบบเต็มจอในแอป", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(.footnote)
                }
                .tint(AppTheme.primary)
            } else {
                Button {
                    safariPage = SafariPage(url: url)
                } label: {
                    Label("ดู Trailer ในแอป", systemImage: "play.rectangle.fill")
                        .bold()
                        .foregroundStyle(AppTheme.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .appCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    // ลิงก์ itch.io ที่เปิดได้จริงเท่านั้น (ต้องขึ้นต้น http/https) → ไม่ผ่าน = ไม่โชว์ปุ่ม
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
