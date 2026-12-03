//
//  EditGameView.swift
//  IndieNest
//
//  ฟอร์ม "แก้ไขเกม" — เฉพาะ Developer เจ้าของเกม
//  เติมค่าเดิมให้ทุกช่อง → กด "บันทึก" → อัปเดตตาราง games → ปิดฟอร์ม → หน้าเดิมโหลดข้อมูลใหม่
//

import SwiftUI

struct EditGameView: View {
    @Environment(AuthManager.self) private var auth
    @Environment(\.dismiss) private var dismiss

    private let gameId: Int64
    private let genreOptions: [String]
    private let onSaved: () -> Void

    @State private var title: String
    @State private var genre: String
    @State private var coverURL: String
    @State private var itchURL: String
    @State private var trailerURL: String
    @State private var errorMessage = ""

    init(game: GameSummary, onSaved: @escaping () -> Void = {}) {
        gameId = game.id
        self.onSaved = onSaved

        // ประเภทเดิมที่ไม่อยู่ใน GameGenre (เช่น "Horror") ต้องมีในตัวเลือกด้วย
        var options = GameGenre.allCases.map(\.rawValue)
        if !options.contains(game.genre) { options.append(game.genre) }
        genreOptions = options

        _title = State(initialValue: game.title)
        _genre = State(initialValue: game.genre)
        _coverURL = State(initialValue: game.coverURL ?? "")
        _itchURL = State(initialValue: game.itchURL)
        _trailerURL = State(initialValue: game.trailerURL ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("ข้อมูลเกม") {
                    TextField("ชื่อเกม", text: $title)

                    Picker("ประเภท", selection: $genre) {
                        ForEach(genreOptions, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }
                }

                Section("ลิงก์") {
                    TextField("https://...itch.io/...", text: $itchURL)
                        .keyboardType(.URL)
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
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .tint(AppTheme.primary)
            .navigationTitle("แก้ไขเกม")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("ยกเลิก") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("บันทึก", action: save).bold()
                }
            }
        }
    }

    // กด "บันทึก"
    func save() {
        if let problem = CreateGameView.validate(title: title, itchURL: itchURL) {
            errorMessage = problem
            return
        }
        guard let userId = auth.currentUser?.id else { return }

        func trimmed(_ text: String) -> String {
            text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let cover = trimmed(coverURL)
        let trailer = trimmed(trailerURL)

        do {
            try DatabaseManager.shared.updateGame(
                id: gameId,
                ownerId: userId,
                title: trimmed(title),
                genre: genre,
                coverURL: cover.isEmpty ? nil : cover,      // ว่าง = ไม่มีรูปปก
                itchURL: trimmed(itchURL),
                trailerURL: trailer.isEmpty ? nil : trailer)
            onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
