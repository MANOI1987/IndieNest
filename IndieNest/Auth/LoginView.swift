//
//  LoginView.swift
//  IndieNest
//
//  หน้าที่ของไฟล์นี้: หน้าจอ "เข้าสู่ระบบ"
//  ผู้ใช้กรอก Email หรือ Username + Password แล้วกดปุ่ม
//  → ส่งไปให้ AuthManager เช็ก → ถ้าถูกแอปจะเปลี่ยนไปหน้าหลักเอง
//
//  บัญชีทดสอบ (รหัสผ่านทุกบัญชี test1234):
//      player1 – player6  (ผู้เล่น)
//      dev1, dev2         (ผู้พัฒนาเกม)
//

import SwiftUI     // ชุดคำสั่งสร้างหน้าจอของ Apple

// struct ... : View = ประกาศว่านี่คือ "หน้าจอ" 1 หน้า
struct LoginView: View {

    // ดึง AuthManager ตัวเดียวกับทั้งแอปมาใช้ (ส่งมาจาก IndieNestApp ด้วย .environment)
    @Environment(AuthManager.self) private var auth

    // @State = ตัวแปรของหน้าจอนี้ เปลี่ยนค่าเมื่อไหร่ หน้าจอจะวาดใหม่เอง
    @State private var username = ""        // ข้อความในช่อง Email/Username
    @State private var password = ""        // ข้อความในช่อง Password
    @State private var errorMessage = ""    // ข้อความ error สีแดง ("" = ไม่มี error)

    // body = สิ่งที่จะแสดงบนหน้าจอ
    var body: some View {
        // NavigationStack = ทำให้กดลิงก์ไปหน้าอื่นได้ (ใช้ไปหน้าสมัครสมาชิก)
        NavigationStack {
            // VStack = เรียงของจากบนลงล่าง, spacing = ระยะห่างระหว่างแต่ละชิ้น
            VStack(spacing: 20) {
                Spacer()    // ช่องว่างยืดได้ ดันเนื้อหาให้อยู่กลางจอ

                // ---------- ส่วนหัว: โลโก้ + ชื่อแอป ----------
                Image(systemName: "gamecontroller.fill")    // ไอคอนจอยเกม (ไอคอนสำเร็จรูปของ Apple)
                    .font(.system(size: 60))                // ขนาดไอคอน
                    .foregroundStyle(.purple)               // สีม่วง
                Text("IndieNest")                           // ชื่อแอป
                    .font(.largeTitle)                      // ตัวใหญ่สุด
                    .bold()                                 // ตัวหนา
                Text("ค้นหาและรีวิวเกม Indie จาก itch.io")   // คำอธิบายแอป
                    .foregroundStyle(.secondary)            // สีเทา

                // ---------- ช่องกรอกข้อมูล ----------
                VStack(spacing: 12) {
                    // TextField = ช่องพิมพ์ข้อความ
                    // $username = ผูกช่องนี้กับตัวแปร username (พิมพ์อะไร ค่าในตัวแปรเปลี่ยนตาม)
                    TextField("Email หรือ Username", text: $username)
                        .textInputAutocapitalization(.never)            // ไม่เปลี่ยนตัวแรกเป็นตัวพิมพ์ใหญ่
                        .autocorrectionDisabled()                       // ปิดแก้คำอัตโนมัติ
                        .padding()                                      // เว้นขอบด้านใน
                        .background(Color(.secondarySystemBackground))  // พื้นหลังสีเทาอ่อน
                        .clipShape(RoundedRectangle(cornerRadius: 10))  // มุมโค้ง

                    // SecureField = ช่องรหัสผ่าน (พิมพ์แล้วขึ้นเป็นจุด •••)
                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // ---------- ข้อความ error ----------
                // แสดงเฉพาะตอนที่มีข้อความ error (ไม่ว่าง)
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundStyle(.red)      // สีแดง
                        .font(.footnote)            // ตัวเล็ก
                }

                // ---------- ปุ่มเข้าสู่ระบบ ----------
                Button {
                    // สิ่งที่ทำเมื่อกดปุ่ม:
                    // เรียก auth.login(...) → ได้ nil (สำเร็จ) หรือข้อความ error
                    // ?? "" = ถ้าได้ nil ให้ใช้ "" แทน (= ไม่มี error)
                    // ถ้าสำเร็จ AuthManager จะเปลี่ยน currentUser → แอปไปหน้าหลักเอง
                    errorMessage = auth.login(usernameOrEmail: username, password: password) ?? ""
                } label: {
                    // หน้าตาของปุ่ม
                    Text("เข้าสู่ระบบ")
                        .bold()
                        .frame(maxWidth: .infinity)     // ปุ่มกว้างเต็มจอ
                        .padding()
                        .background(.purple)            // พื้นปุ่มสีม่วง
                        .foregroundStyle(.white)        // ตัวหนังสือสีขาว
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // ---------- ลิงก์ไปหน้าสมัครสมาชิก ----------
                // NavigationLink = กดแล้วเปิดหน้าใหม่ (RegisterView) ซ้อนขึ้นมา
                NavigationLink("ยังไม่มีบัญชี? สมัครสมาชิก") {
                    RegisterView()
                }

                Spacer()

                // ข้อความบอกบัญชีทดสอบ (ไว้ใช้ตอนพัฒนา/สาธิต)
                Text("ทดสอบ: player1 / test1234")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(24)    // เว้นขอบรอบๆ ทั้งหน้าจอ 24 จุด
        }
    }
}

// #Preview = ตัวอย่างหน้าจอที่เห็นใน Canvas ด้านขวาของ Xcode (ไม่ต้องกด Run)
#Preview {
    LoginView()
        .environment(AuthManager())     // ต้องส่ง AuthManager ให้ด้วย เพราะ LoginView ใช้ @Environment
}
