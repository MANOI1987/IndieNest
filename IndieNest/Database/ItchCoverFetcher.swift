//
//  ItchCoverFetcher.swift
//  IndieNest
//
//  ดึงรูปปกเกมจากหน้า itch.io อัตโนมัติ
//  ทุกหน้าเกมบน itch.io มีแท็ก  <meta property="og:image" content="ลิงก์รูปปก">
//  (แท็กเดียวกับที่ LINE / Facebook ใช้โชว์รูปตอนแชร์ลิงก์)
//  → โหลดหน้าเว็บมา แล้วหาลิงก์รูปจากแท็กนี้
//

import Foundation

enum ItchCoverFetcher {

    // โหลดหน้าเกมจาก itch.io แล้วคืนลิงก์รูปปก (nil = หาไม่เจอ / ไม่มีเน็ต)
    static func fetchCoverURL(from itchURL: String) async -> String? {
        guard let url = URL(string: itchURL.trimmingCharacters(in: .whitespaces)) else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 10)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let html = String(data: data, encoding: .utf8) else { return nil }
        return coverURL(fromHTML: html)
    }

    // หาลิงก์รูปจากแท็ก og:image ในหน้าเว็บ (แยกออกมาเพื่อเขียนเทสได้โดยไม่ต้องต่อเน็ต)
    // รองรับทั้ง property ก่อน content และ content ก่อน property
    static func coverURL(fromHTML html: String) -> String? {
        let patterns = [
            #"<meta[^>]*property=["']og:image["'][^>]*content=["']([^"']+)["']"#,
            #"<meta[^>]*content=["']([^"']+)["'][^>]*property=["']og:image["']"#,
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                  let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
                  let range = Range(match.range(at: 1), in: html) else { continue }
            // ในหน้าเว็บ & เขียนเป็น &amp; → แปลงกลับ
            let link = String(html[range]).replacingOccurrences(of: "&amp;", with: "&")
            if link.lowercased().hasPrefix("http") { return link }
        }
        return nil
    }
}
