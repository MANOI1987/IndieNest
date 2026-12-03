//
//  ReviewSection.swift
//  IndieNest
//
//  ส่วนรีวิวในหน้า Game Details
//    - ดูรีวิวทั้งหมด (ใหม่สุดอยู่บน)
//    - ยังไม่เคยรีวิว → ปุ่ม "เขียนรีวิว"
//    - เคยรีวิวแล้ว → ปุ่ม "แก้ไขรีวิวของฉัน" (แก้ได้เฉพาะของตัวเอง)
//  ใช้ VStack ธรรมดา (ไม่ใช่ List) เพราะอยู่ใน ScrollView ของหน้า Game Details
//

import SwiftUI

struct ReviewSection: View {

    @Environment(AuthManager.self) private var auth

    let gameId: Int64
    var onSaved: () -> Void = {}            // บอกหน้าแม่ให้โหลดคะแนนเฉลี่ยใหม่

    @State private var reviews: [ReviewWithAuthor] = []
    @State private var myReview: Review?    // รีวิวของเรา (nil = ยังไม่เคยรีวิว)
    @State private var showForm = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // หัวข้อ + ปุ่มเขียน/แก้ไข
            HStack {
                Text("รีวิว (\(reviews.count))")
                    .font(.title3)
                    .bold()
                Spacer()
                if auth.currentUser != nil {
                    Button(myReview == nil ? "เขียนรีวิว" : "แก้ไขรีวิวของฉัน") {
                        showForm = true
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }

            // รายการรีวิว
            if reviews.isEmpty {
                Text("ยังไม่มีรีวิว เป็นคนแรกที่รีวิวเกมนี้!")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(reviews) { review in
                    ReviewRow(review: review,
                              isMine: review.userId == auth.currentUser?.id)
                }
            }
        }
        .onAppear(perform: load)
        .sheet(isPresented: $showForm) {
            ReviewFormView(gameId: gameId, existing: myReview) {
                load()
                onSaved()
            }
        }
    }

    // โหลดรีวิวทั้งหมด + รีวิวของเรา
    func load() {
        let db = DatabaseManager.shared
        reviews = (try? db.fetchReviews(gameId: gameId)) ?? []
        if let userId = auth.currentUser?.id {
            myReview = try? db.fetchMyReview(gameId: gameId, userId: userId)
        }
    }
}

// MARK: - แถวรีวิว 1 รีวิว

private struct ReviewRow: View {
    let review: ReviewWithAuthor
    let isMine: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(review.username).bold()
                if isMine {
                    Text("ของฉัน")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.blue.opacity(0.15))
                        .clipShape(Capsule())
                }
                Spacer()
                Text(review.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            StarRatingView(rating: .constant(review.rating), isEditable: false, size: 13)
            if let comment = review.comment, !comment.isEmpty {
                Text(comment)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - ฟอร์มเขียน / แก้ไขรีวิว

struct ReviewFormView: View {

    @Environment(AuthManager.self) private var auth
    @Environment(\.dismiss) private var dismiss

    let gameId: Int64
    let existing: Review?               // มีค่า = แก้ไขรีวิวเดิม
    var onSaved: () -> Void = {}

    @State private var rating = 0
    @State private var comment = ""
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("ให้ดาว") {
                    StarRatingView(rating: $rating, size: 30)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                Section("ความคิดเห็น (ไม่ใส่ก็ได้)") {
                    TextField("เล่าให้ฟังหน่อย เกมนี้เป็นยังไง", text: $comment, axis: .vertical)
                        .lineLimit(3...6)
                }
                if !errorMessage.isEmpty {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle(existing == nil ? "เขียนรีวิว" : "แก้ไขรีวิว")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("ยกเลิก") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("บันทึก", action: save).bold()
                }
            }
            // แก้ไข → เติมดาวและข้อความเดิมให้
            .onAppear {
                if let existing {
                    rating = existing.rating
                    comment = existing.comment ?? ""
                }
            }
        }
    }

    func save() {
        if rating == 0 {
            errorMessage = "กรุณาเลือกดาว 1-5 ดวง"
            return
        }
        guard let userId = auth.currentUser?.id else { return }
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try DatabaseManager.shared.saveReview(gameId: gameId, userId: userId,
                                                  rating: rating,
                                                  comment: text.isEmpty ? nil : text)
            onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("player1 (มีรีวิวแล้ว)") {
    ScrollView {
        ReviewSection(gameId: 1).padding()
    }
    .environment(previewAuth("player1"))
}
