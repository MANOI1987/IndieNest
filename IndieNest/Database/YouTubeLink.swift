//
//  YouTubeLink.swift
//  IndieNest
//
//  ดึงรหัสวิดีโอ (Video ID) จากลิงก์ YouTube เพื่อทำรูปปกวิดีโอ (thumbnail)
//  รองรับ:  youtube.com/watch?v=ID,  youtu.be/ID,  youtube.com/shorts/ID
//

import Foundation

enum YouTubeLink {

    // คืน Video ID หรือ nil ถ้าไม่ใช่ลิงก์ YouTube
    static func videoID(from link: String) -> String? {
        guard let url = URL(string: link.trimmingCharacters(in: .whitespaces)),
              let host = url.host?.lowercased() else { return nil }

        var id: String?
        if host.hasSuffix("youtu.be") {
            id = url.pathComponents.dropFirst().first                         // youtu.be/ID
        } else if host.hasSuffix("youtube.com") {
            if url.pathComponents.count >= 3, url.pathComponents[1] == "shorts" {
                id = url.pathComponents[2]                                    // youtube.com/shorts/ID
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

    // ลิงก์รูปปกวิดีโอ ขนาด hq (480x360)
    static func thumbnailURL(for link: String) -> URL? {
        guard let id = videoID(from: link) else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(id)/hqdefault.jpg")
    }
}
