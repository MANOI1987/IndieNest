//
//  StarRatingView.swift
//  IndieNest
//
//  ดาว 1-5 ดวง ใช้ได้ 2 แบบ
//    แสดงอย่างเดียว:  StarRatingView(rating: .constant(4), isEditable: false)
//    กดเลือกดาวได้:   StarRatingView(rating: $myRating)
//

import SwiftUI

struct StarRatingView: View {

    @Binding var rating: Int        // จำนวนดาวที่เลือก (0 = ยังไม่เลือก)
    var maxRating = 5
    var isEditable = true
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(star <= rating ? AppTheme.accent : .gray.opacity(0.5))
                    .onTapGesture {
                        if isEditable { rating = star }     // กดดาวดวงที่ n → ให้ n ดาว
                    }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("คะแนน")
        .accessibilityValue("\(rating) จาก \(maxRating) ดาว")
        // VoiceOver: ปัดขึ้น/ลงเพื่อเพิ่ม/ลดดาว
        .accessibilityAdjustableAction { direction in
            guard isEditable else { return }
            switch direction {
            case .increment: rating = min(rating + 1, maxRating)
            case .decrement: rating = max(rating - 1, 1)
            @unknown default: break
            }
        }
    }
}

#Preview {
    @Previewable @State var rating = 3
    VStack(spacing: 20) {
        StarRatingView(rating: $rating)
        Text("เลือก \(rating) ดาว")
        StarRatingView(rating: .constant(4), isEditable: false, size: 14)
    }
}
