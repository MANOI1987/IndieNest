//
//  CreateGameView.swift
//  IndieNest
//
//  ไฟล์นี้คืออะไร:
//  ฟอร์ม "โพสต์เกมใหม่" (Create Game Form) — เฉพาะ Developer (Issue #3)
//  กรอก: ชื่อเกม, ประเภท, ลิงก์ itch.io (รูปปกดึงจาก itch.io ให้อัตโนมัติ)
//  กด "โพสต์เกม" → บันทึกลงตาราง games → ปิดฟอร์ม → เกมขึ้นใน My Games และ Home Feed
//

import SwiftUI

struct CreateGameView: View {
    @Environment(AuthManager.self) private var auth
    @Environment(\.dismiss) private var dismiss      // ใช้ปิดหน้านี้

    // ฟังก์ชันที่จะเรียกหลังบันทึกสำเร็จ (หน้า My Games ส่งมา เพื่อโหลดรายการใหม่)
    var onSaved: () -> Void = {}

    // ค่าที่ผู้ใช้กรอก
    @State private var title = ""
    @State private var genre = GameGenre.action.rawValue   // ประเภทเริ่มต้น
    @State private var coverURL = ""
    @State private var itchURL = ""
    @State private var trailerURL = ""              // ลิงก์ตัวอย่างเกม YouTube (ไม่ใส่ก็ได้)
    @State private var errorMessage = ""
    @State private var isSaving = false             // true = กำลังดึงรูปปก + บันทึก (กันกดซ้ำ)

    var body: some View {
        NavigationStack {
            Form {
                Section("ข้อมูลเกม") {
                    TextField("ชื่อเกม", text: $title)

                    // เลือกประเภทเกมจากรายการใน GameGenre
                    Picker("ประเภท", selection: $genre) {
                        ForEach(GameGenre.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item.rawValue)
                        }
                    }
                }

                Section {
                    TextField("https://...itch.io/...", text: $itchURL)
                        .keyboardType(.URL)                     // แป้นพิมพ์สำหรับพิมพ์ลิงก์
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("ลิงก์รูปปก (ไม่ต้องใส่ก็ได้)", text: $coverURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Trailer URL (YouTube - Optional)", text: $trailerURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("ลิงก์")
                } footer: {
                    Text("ใส่แค่ลิงก์ itch.io ก็พอ ระบบจะดึงรูปปกจากหน้าเกมให้อัตโนมัติ (ใส่ลิงก์รูปเองเฉพาะตอนอยากใช้รูปอื่น)")
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("โพสต์เกมใหม่")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // ปุ่มซ้ายบน: ยกเลิก
                ToolbarItem(placement: .cancellationAction) {
                    Button("ยกเลิก") { dismiss() }
                }
                // ปุ่มขวาบน: บันทึก
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()          // กำลังดึงรูปปกจาก itch.io
                    } else {
                        Button("โพสต์เกม") {
                            Task { await save() }   // save เป็น async เพราะต้องรอโหลดหน้า itch.io
                        }
                        .bold()
                    }
                }
            }
        }
    }

    // กด "โพสต์เกม"
    func save() async {
        // 1) เช็กข้อมูลก่อน
        if let problem = CreateGameView.validate(title: title, itchURL: itchURL) {
            errorMessage = problem
            return
        }
        guard let userId = auth.currentUser?.id else { return }
        isSaving = true
        defer { isSaving = false }

        // 2) ไม่ได้ใส่ลิงก์รูปเอง → ไปดึงรูปปกจากหน้า itch.io (หาไม่เจอก็โพสต์ได้ จะโชว์ไอคอน 🎮)
        var cover = coverURL.trimmingCharacters(in: .whitespaces)
        if cover.isEmpty {
            cover = await ItchCoverFetcher.fetchCoverURL(from: itchURL) ?? ""
        }

        let trimmedTrailer = trailerURL.trimmingCharacters(in: .whitespacesAndNewlines)

        // 3) บันทึกลงฐานข้อมูล
        do {
            _ = try DatabaseManager.shared.createGame(
                developerId: userId,
                title: title.trimmingCharacters(in: .whitespaces),      // ตัดช่องว่างหัว-ท้าย
                genre: genre,
                coverURL: cover.isEmpty ? nil : cover,                  // ว่าง = ไม่มีรูปปก
                itchURL: itchURL.trimmingCharacters(in: .whitespaces),
                trailerURL: trimmedTrailer.isEmpty ? nil : trimmedTrailer)   // ว่าง = ไม่มีตัวอย่างเกม
            onSaved()       // 4) บอกหน้า My Games ให้โหลดใหม่
            dismiss()       // 5) ปิดฟอร์ม
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // ตรวจข้อมูลในฟอร์ม: คืนข้อความ error ถ้าผิด, คืน nil ถ้าถูกต้อง
    // (static = เรียกได้โดยไม่ต้องสร้างหน้าจอ → เขียนเทสได้ง่าย)
    static func validate(title: String, itchURL: String) -> String? {
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            return "กรุณากรอกชื่อเกม"
        }
        let link = itchURL.trimmingCharacters(in: .whitespaces).lowercased()
        if !link.hasPrefix("http") {
            return "ลิงก์ itch.io ต้องขึ้นต้นด้วย http:// หรือ https://"
        }
        if !link.contains("itch.io") {
            return "ลิงก์ต้องเป็นของ itch.io"
        }
        return nil
    }
}

// ตัวอย่างใน Canvas
#Preview {
    let auth = AuthManager(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    _ = auth.login(usernameOrEmail: "dev1", password: "test1234")
    return CreateGameView().environment(auth)
}
