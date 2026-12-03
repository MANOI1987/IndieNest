//
//  AppTheme.swift
//  IndieNest
//
//  สีกลางของทั้งแอป (อิงโทนจากไอคอน IndieNest) รองรับ Light / Dark Mode
//  ใช้แบบนี้:  .foregroundStyle(AppTheme.accent)   หรือ   .appCard()
//  อยากเปลี่ยนสีทั้งแอป → แก้ที่ไฟล์นี้ไฟล์เดียว
//

import SwiftUI
import UIKit

enum AppTheme {

    // MARK: - สีหลัก

    /// ปุ่มหลัก, แท็บที่เลือก, ลิงก์, ปุ่ม Back
    static let primary = dynamic(light: 0x3B2E7E, dark: 0x7C6FE0)
    /// ปุ่มเด่น, ดาวเรตติ้ง, ไฮไลต์
    static let accent = Color(hex: 0xF28C28)
    /// ปุ่ม Bookmark / การลบ / แจ้งเตือน
    static let coral = Color(hex: 0xE85454)
    /// พื้นหลังหน้าจอ
    static let surface = dynamic(light: 0xF6F7FB, dark: 0x121526)
    /// พื้นหลังการ์ด
    static let cardBackground = dynamic(light: 0xFFFFFF, dark: 0x1D213B)

    static let cardCornerRadius: CGFloat = 14

    // MARK: - ป้ายประเภทเกม (พื้นจาง 14% + ตัวอักษรสีเข้มของสีเดียวกัน)

    static func genreTagColors(for genre: String) -> (background: Color, foreground: Color) {
        let base: Color
        let pink = Color(hex: 0xE86399)     // ชมพู
        let blue = Color(hex: 0x4EA8DE)     // ฟ้า
        let green = Color(hex: 0x3FA36C)    // เขียว
        let yellow = Color(hex: 0xE5A93B)   // เหลือง

        // "Other" และค่าที่ไม่รู้จัก ใช้สีหลัก (ม่วง)
        switch GameGenre(rawValue: genre) {
        case .action, .fighting, .racing, .sports:                    base = yellow
        case .adventure, .simulation, .strategy, .survival:           base = green
        case .puzzle, .educational, .platformer, .cardGame:           base = blue
        case .interactiveFiction, .rhythm, .rolePlaying, .visualNovel: base = pink
        case .shooter:                                                base = coral
        case .other:                                                  base = primary
        case nil:   base = genre == "Horror" ? pink : primary   // Horror = ข้อมูลเดิมในฐานข้อมูล
        }
        return (base.opacity(0.14), base)
    }

    // สร้างสีที่เปลี่ยนเองตาม Light / Dark Mode
    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

// MARK: - สไตล์การ์ดกลาง (พื้นการ์ด + มุมมน 14 + เงาบางๆ)

extension View {
    func appCard() -> some View {
        self
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
            .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

// MARK: - สร้างสีจากรหัส hex เช่น 0x3B2E7E

extension Color {
    init(hex: UInt32) {
        self.init(UIColor(hex: hex))
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
