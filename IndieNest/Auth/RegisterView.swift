//
//  RegisterView.swift
//  IndieNest
//
//  หน้าที่ของไฟล์นี้: หน้าจอ "สมัครสมาชิก"
//  กรอก Username, Email, Password (2 ครั้ง) และเลือกบทบาท Player หรือ Developer
//  → ส่งไปให้ AuthManager บันทึกลงฐานข้อมูล → สมัครสำเร็จแล้วล็อกอินให้อัตโนมัติ
//
//  ความต่างของ 2 บทบาท:
//      Player    = เล่นเกม เขียนรีวิว บันทึกเกมที่ชอบ
//      Developer = ทำได้เหมือน Player + โพสต์เกมของตัวเองได้
//

import SwiftUI

struct RegisterView: View {

    // AuthManager ตัวเดียวกับทั้งแอป
    @Environment(AuthManager.self) private var auth

    // ตัวแปรเก็บค่าที่ผู้ใช้กรอก (ผูกกับช่องกรอกแต่ละช่อง)
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""     // ช่องยืนยันรหัสผ่าน (ต้องตรงกับ password)
    @State private var role = "player"          // บทบาทที่เลือก เริ่มต้นเป็น player
    @State private var errorMessage = ""        // ข้อความ error ("" = ไม่มี)

    var body: some View {
        // Form = หน้าแบบฟอร์มสำเร็จรูปของ iOS (แบ่งเป็นกล่องๆ ให้อัตโนมัติ)
        Form {

            // ---------- กล่องที่ 1: ข้อมูลบัญชี ----------
            // Section("หัวข้อ") = กล่อง 1 กล่องในฟอร์ม
            Section("ข้อมูลบัญชี") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)    // ไม่ขึ้นตัวพิมพ์ใหญ่อัตโนมัติ
                    .autocorrectionDisabled()               // ไม่แก้คำอัตโนมัติ
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)            // แป้นพิมพ์แบบมีปุ่ม @
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)            // ช่องรหัสผ่าน (ขึ้นเป็นจุด)
                SecureField("ยืนยัน Password", text: $confirmPassword)
            }

            // ---------- กล่องที่ 2: เลือกบทบาท ----------
            Section("คุณคือ") {
                // Picker = ตัวเลือก, selection: $role = เลือกอันไหน ค่า role จะเปลี่ยนตาม
                Picker("บทบาท", selection: $role) {
                    Text("🎮 Player").tag("player")         // .tag = ค่าที่จะเก็บลง role เมื่อเลือกอันนี้
                    Text("🛠 Developer").tag("developer")
                }
                .pickerStyle(.segmented)    // หน้าตาแบบปุ่มเลือกแบ่งครึ่ง

                // คำอธิบายเปลี่ยนตามบทบาทที่เลือก
                // (เงื่อนไข ? ค่าถ้าจริง : ค่าถ้าไม่จริง)
                Text(role == "player"
                     ? "เล่นเกม เขียนรีวิว และบันทึกเกมที่ชอบ"
                     : "โพสต์เกมของตัวเองจาก itch.io ได้ด้วย")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // ---------- กล่อง error (โชว์เฉพาะตอนมี error) ----------
            if !errorMessage.isEmpty {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }

            // ---------- กล่องปุ่มสมัคร ----------
            Section {
                Button("สมัครสมาชิก") {
                    // ส่งข้อมูลทั้งหมดให้ AuthManager
                    // ได้ nil = สำเร็จ (แอปจะล็อกอินแล้วไปหน้าหลักเอง)
                    // ได้ข้อความ = ไม่สำเร็จ เช่น "ชื่อผู้ใช้นี้มีคนใช้แล้ว" → เอาไปโชว์
                    errorMessage = auth.register(username: username, email: email,
                                                 password: password,
                                                 confirmPassword: confirmPassword,
                                                 role: role) ?? ""
                }
                .bold()
                .frame(maxWidth: .infinity)     // ปุ่มอยู่กลางกล่อง
            }
        }
        .navigationTitle("สมัครสมาชิก")     // ชื่อหน้าด้านบน
    }
}

// ตัวอย่างใน Canvas (ใส่ NavigationStack ให้เห็นชื่อหน้าด้านบนด้วย)
#Preview {
    NavigationStack {
        RegisterView()
    }
    .environment(AuthManager())
}
