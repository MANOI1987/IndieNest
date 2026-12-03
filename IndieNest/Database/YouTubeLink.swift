//
//  YouTubeLink.swift
//  IndieNest
//
//  ดึงรหัสวิดีโอ (Video ID) จากลิงก์ YouTube เพื่อเล่นวิดีโอและทำรูปปก (thumbnail)
//  รองรับ:  youtube.com/watch?v=ID,  youtu.be/ID,  youtube.com/shorts/ID,  youtube.com/embed/ID
//

import Foundation

enum YouTubeLink {

    // คืน Video ID หรือ nil ถ้าไม่ใช่ลิงก์ YouTube
    static func videoID(from link: String) -> String? {
        guard let url = URL(string: link.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = url.host?.lowercased() else { return nil }

        var id: String?
        if host.hasSuffix("youtu.be") {
            id = url.pathComponents.dropFirst().first                         // youtu.be/ID
        } else if host.hasSuffix("youtube.com") {
            if url.pathComponents.count >= 3, ["shorts", "embed"].contains(url.pathComponents[1]) {
                id = url.pathComponents[2]                                    // shorts/ID หรือ embed/ID
            } else {
                id = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                    .queryItems?.first(where: { $0.name == "v" })?.value      // youtube.com/watch?v=ID
            }
        }
        // ID ของ YouTube = ตัวอักษร ตัวเลข - และ _ เท่านั้น
        guard let id, !id.isEmpty,
              id.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }) else { return nil }
        return id
    }

    // ลิงก์สำหรับเล่นวิดีโอในแอป (inline)
    static func embedURL(videoID: String) -> URL? {
        URL(string: "https://www.youtube.com/embed/\(videoID)?playsinline=1&rel=0")
    }

    // ลิงก์หน้าดูวิดีโอปกติ (ใช้เปิดใน Safari sheet)
    static func watchURL(videoID: String) -> URL? {
        URL(string: "https://www.youtube.com/watch?v=\(videoID)")
    }

    // ลิงก์เว็บที่เปิดในแอปได้ (http/https เท่านั้น) ถ้าพิมพ์มาไม่มี https:// จะเติมให้
    // สำคัญ: SFSafariViewController จะแครชถ้าได้ลิงก์ที่ไม่ใช่ http/https
    static func webURL(from link: String) -> URL? {
        var text = link.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return nil }
        if !text.contains(":") { text = "https://" + text }
        guard let url = URL(string: text),
              let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              url.host?.contains(".") == true else { return nil }
        return url
    }

    // ลิงก์รูปปกวิดีโอ ขนาด hq (480x360)
    static func thumbnailURL(for link: String) -> URL? {
        guard let id = videoID(from: link) else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(id)/hqdefault.jpg")
    }
}
