//
//  TrailerPlayerView.swift
//  IndieNest
//
//  ตัวเล่นตัวอย่างเกมภายในแอป
//    - YouTubePlayerView : เล่น YouTube แบบ inline ด้วย WKWebView
//    - SafariView        : เปิดเว็บเป็น sheet ในแอป (ตัวสำรอง / ลิงก์ที่ไม่ใช่ YouTube)
//  ส่วนดึง Video ID อยู่ที่ Database/YouTubeLink.swift
//

import SafariServices
import SwiftUI
import WebKit

struct YouTubePlayerView: UIViewRepresentable {
    let videoID: String

    // จำว่าโหลดวิดีโอไหนไปแล้ว → หน้าจอวาดใหม่ วิดีโอจะไม่เริ่มใหม่
    final class Coordinator {
        var loadedID: String?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true                 // เล่นในหน้า ไม่เด้งเต็มจอเอง
        config.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false              // ให้เลื่อนหน้า Detail ได้ตามปกติ
        webView.isOpaque = false
        webView.backgroundColor = .black
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedID != videoID,
              let url = YouTubeLink.embedURL(videoID: videoID) else { return }
        context.coordinator.loadedID = videoID
        var request = URLRequest(url: url)
        // YouTube ต้องการ Referer ไม่งั้นขึ้น Error 153
        request.setValue("https://indienest.app", forHTTPHeaderField: "Referer")
        webView.load(request)
    }
}

// ข้อมูลหน้าเว็บที่จะเปิดใน sheet
struct SafariPage: Identifiable {
    let url: URL            // ต้องเป็น http/https เท่านั้น
    var id: URL { url }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
