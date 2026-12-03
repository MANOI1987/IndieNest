//
//  ProfileView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  หน้า "โปรไฟล์" ของคนที่ล็อกอินอยู่ (Issue #3)
//  หน้าตาเปลี่ยนตามบทบาท:
//      Player    → ข้อมูลผู้ใช้ + จำนวนรีวิว/เกมที่บันทึก + ออกจากระบบ
//      Developer → เหมือน Player + ปุ่มไปหน้า "เกมของฉัน" (My Games)
//

import SwiftUI

struct ProfileView: View {
    // คนที่ล็อกอินอยู่ (มาจาก AuthManager ตัวเดียวกับทั้งแอป)
    @Environment(AuthManager.self) private var auth

    // ตัวเลขสถิติ (โหลดจากฐานข้อมูลตอนเปิดหน้า)
    @State private var reviewCount = 0        // จำนวนรีวิวที่เขียน
    @State private var bookmarkCount = 0      // จำนวนเกมที่บันทึกไว้
    @State private var myGameCount = 0        // จำนวนเกมที่โพสต์ (เฉพาะ developer)

    // true = โชว์หน้าต่างถามยืนยันก่อนออกจากระบบ
    @State private var showLogoutConfirm = false

    var body: some View {
        NavigationStack {
            // List = รายการแบบหน้า Settings ของ iPhone
            List {
                // ---------- ส่วนหัว: รูปโปรไฟล์ + ชื่อ + บทบาท ----------
                Section {
                    HStack(spacing: 16) {
                        // วงกลมที่มีตัวอักษรแรกของชื่อ (แทนรูปโปรไฟล์)
                        Text(firstLetter)
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(auth.isDeveloper ? AppTheme.accent : AppTheme.primary)   // สีตามบทบาท
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text(auth.currentUser?.username ?? "-")         // ชื่อผู้ใช้
                                .font(.title2)
                                .bold()
                            Text(auth.currentUser?.email ?? "-")            // อีเมล
                                .foregroundStyle(.secondary)
                            // ป้ายบทบาท
                            Text(auth.isDeveloper ? "🛠 Developer" : "🎮 Player")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(.secondary.opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.vertical, 8)
                }

                // ---------- สถิติ ----------
                Section("กิจกรรมของฉัน") {
                    // LabeledContent = แถวที่มีชื่ออยู่ซ้าย ค่าอยู่ขวา
                    LabeledContent("รีวิวที่เขียน", value: "\(reviewCount) รีวิว")
                    LabeledContent("เกมที่บันทึกไว้", value: "\(bookmarkCount) เกม")
                    if auth.isDeveloper {
                        LabeledContent("เกมที่โพสต์", value: "\(myGameCount) เกม")
                    }
                    if let date = auth.currentUser?.createdAt {
                        // .formatted = แปลงวันที่เป็นข้อความอ่านง่าย
                        LabeledContent("สมัครเมื่อ", value: date.formatted(date: .abbreviated, time: .omitted))
                    }
                }

                // ---------- เมนูของทุกคน ----------
                Section {
                    // กดแล้วไปหน้า "เกมที่บันทึกไว้" (My Bookmarks)
                    NavigationLink {
                        BookmarksView()
                    } label: {
                        Label("เกมที่บันทึกไว้ (My Bookmarks)", systemImage: "bookmark")
                    }
                }

                // ---------- เมนูของ Developer เท่านั้น ----------
                if auth.isDeveloper {
                    Section("สำหรับ Developer") {
                        // กดแล้วไปหน้า "เกมของฉัน"
                        NavigationLink {
                            MyGamesView()
                        } label: {
                            Label("เกมของฉัน (My Games)", systemImage: "gamecontroller")
                        }
                    }
                }

                // ---------- ออกจากระบบ ----------
                Section {
                    Button("ออกจากระบบ", role: .destructive) {   // .destructive = ตัวหนังสือสีแดง
                        showLogoutConfirm = true                 // ถามยืนยันก่อน
                    }
                }
            }
            .navigationTitle("โปรไฟล์")
            .onAppear(perform: loadStats)           // เปิดหน้า → โหลดตัวเลขสถิติ
            // หน้าต่างถามยืนยันการออกจากระบบ
            .confirmationDialog("ออกจากระบบใช่ไหม?", isPresented: $showLogoutConfirm,
                                titleVisibility: .visible) {
                Button("ออกจากระบบ", role: .destructive) {
                    auth.logout()       // ออกจากระบบ → แอปกลับไปหน้า Login เอง
                }
                Button("ยกเลิก", role: .cancel) {}
            }
        }
    }

    // ตัวอักษรแรกของชื่อ (ตัวพิมพ์ใหญ่) เช่น "player1" → "P"
    var firstLetter: String {
        String(auth.currentUser?.username.prefix(1) ?? "?").uppercased()
    }

    // ดึงตัวเลขสถิติจากฐานข้อมูล
    func loadStats() {
        guard let userId = auth.currentUser?.id else { return }    // ยังไม่ล็อกอิน → ไม่ต้องทำอะไร
        let db = DatabaseManager.shared
        reviewCount = (try? db.countReviews(userId: userId)) ?? 0
        bookmarkCount = (try? db.fetchBookmarkedGames(userId: userId).count) ?? 0
        myGameCount = (try? db.fetchGames(developerId: userId).count) ?? 0
    }
}

// ---------- ตัวอย่างใน Canvas ----------
// ใช้ AuthManager ที่ล็อกอินไว้แล้ว จะได้เห็นหน้าตาจริง
#Preview("Developer (dev1)") {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "dev1", password: "test1234")
    return ProfileView().environment(auth)
}

#Preview("Player (player1)") {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "player1", password: "test1234")
    return ProfileView().environment(auth)
}
